"""Thin, domain-agnostic wrapper around a CLIPS knowledge base via clipspy."""

from __future__ import annotations

import re
from dataclasses import dataclass
from pathlib import Path

import clips

_SYMBOL_RE = re.compile(r"^[A-Za-z0-9_-]+$")


@dataclass(frozen=True)
class AnswerRecord:
    """One submitted user answer, preserved using CLIPS symbolic identifiers."""

    display_key: str
    attribute: str
    value: str


@dataclass(frozen=True)
class DialogState:
    """Snapshot of the current CLIPS ui-state and any inferred recommendations."""

    kind: str
    display_key: str
    target_attribute: str
    valid_answers: tuple[str, ...]
    recommendations: tuple[str, ...] = ()


class ExpertSystemEngine:
    """Runs a CLIPS knowledge base that exposes `ui-state`, `user-preference`, and `recommendation`."""

    def __init__(self, knowledge_base_path: Path) -> None:
        self._kb_path = Path(knowledge_base_path)
        self._env = clips.Environment()
        self._env.load(str(self._kb_path))
        self._history: list[AnswerRecord] = []
        self._state: DialogState = self.reset()

    @property
    def state(self) -> DialogState:
        return self._state

    @property
    def history(self) -> tuple[AnswerRecord, ...]:
        return tuple(self._history)

    @property
    def can_go_back(self) -> bool:
        return len(self._history) > 0

    def reset(self) -> DialogState:
        """Reset working memory and run inference to the initial dialog state."""
        self._history.clear()
        self._env.reset()
        self._env.run()
        self._state = self._read_state()
        return self._state

    def submit_answer(self, value: str) -> DialogState:
        """Assert the user's symbolic answer into CLIPS and advance inference."""
        if self._state.kind != "question":
            raise RuntimeError("Cannot submit an answer when not in a question state.")

        if value not in self._state.valid_answers:
            raise ValueError(f"Invalid answer symbol: {value!r}")

        self._history.append(
            AnswerRecord(
                display_key=self._state.display_key,
                attribute=self._state.target_attribute,
                value=value,
            )
        )

        self._retract_ui_states()
        self._assert_preference(self._state.target_attribute, value)
        self._env.run()
        self._state = self._read_state()
        return self._state

    def go_back(self) -> DialogState:
        """Step back by replaying all prior domain facts declaratively into a fresh environment."""
        if not self._history:
            return self._state

        self._history.pop()
        self._env.reset()
        for record in self._history:
            self._assert_preference(record.attribute, record.value)
        self._env.run()
        self._state = self._read_state()
        return self._state

    # Use eval() instead of Fact wrappers to avoid clipspy 1.0.6 Fact.__del__ ReleaseFact leak.

    def _assert_preference(self, attribute: str, value: str) -> None:
        if not (_SYMBOL_RE.match(attribute) and _SYMBOL_RE.match(value)):
            raise ValueError(f"Invalid CLIPS symbol(s): {attribute!r}, {value!r}")
        self._env.eval(
            f"(progn (assert (user-preference (attribute {attribute}) (value {value}))) TRUE)"
        )

    def _retract_ui_states(self) -> None:
        self._env.eval("(progn (do-for-all-facts ((?f ui-state)) TRUE (retract ?f)) TRUE)")

    def _read_state(self) -> DialogState:
        ui_count = int(self._env.eval("(length$ (find-all-facts ((?f ui-state)) TRUE))"))
        if ui_count != 1:
            raise RuntimeError(f"Expected exactly 1 active ui-state fact, found {ui_count}.")

        fields = self._env.eval(
            "(do-for-fact ((?f ui-state)) TRUE "
            "(create$ ?f:kind ?f:display-key ?f:target-attribute ?f:valid-answers))"
        )
        kind = str(fields[0])
        display_key = str(fields[1])
        target_attribute = str(fields[2])
        valid_answers = tuple(str(v) for v in fields[3:])

        recommendations: tuple[str, ...] = ()
        if kind == "conclusion":
            recs = self._env.eval(
                "(progn (bind ?r (create$)) "
                "(do-for-all-facts ((?f recommendation)) TRUE (bind ?r (create$ ?r ?f:model))) "
                "?r)"
            )
            recommendations = tuple(str(model) for model in recs)

        return DialogState(
            kind=kind,
            display_key=display_key,
            target_attribute=target_attribute,
            valid_answers=valid_answers,
            recommendations=recommendations,
        )
