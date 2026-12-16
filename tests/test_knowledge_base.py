"""Exhaustive verification of the CLIPS knowledge base, resources, and architecture rules."""

from __future__ import annotations

import re
from pathlib import Path

import pytest

from app.engine import ExpertSystemEngine
from app.gui import ResourceBundle

ROOT = Path(__file__).resolve().parent.parent
KB_PATH = ROOT / "knowledge_base" / "printers.clp"
RES_PATH = ROOT / "resources" / "en.json"


# Complete ground-truth mapping of all 32 paths in the 3D printer flowchart
EXPECTED_PATHS: list[tuple[tuple[str, ...], tuple[str, ...]]] = [
    # Branch 1: Ultra High Print Quality (3)
    (("ultra-high-print-quality", "no"), ("ultimaker-2",)),
    (("ultra-high-print-quality", "yes", "yes"), ("deezmaker-bukobot-v2-duo",)),
    (("ultra-high-print-quality", "yes", "no"), ("deezmaker-bukobot-v2",)),
    # Branch 2: Moddability (7)
    (("moddability", "yes", "assembled"), ("robo3d",)),
    (("moddability", "yes", "kit", "speed"), ("velleman-k8200",)),
    (("moddability", "yes", "kit", "build-volume", "a-lot-more"), ("rigidbot-big",)),
    (
        ("moddability", "yes", "kit", "build-volume", "a-little-more", "community"),
        ("rigidbot-regular",),
    ),
    (
        ("moddability", "yes", "kit", "build-volume", "a-little-more", "company"),
        ("printrbot-metal-plus",),
    ),
    (("moddability", "no", "kit"), ("lulzbot-kittaz",)),
    (("moddability", "no", "assembled"), ("lulzbot-taz-4",)),
    # Branch 3: Ease of Use — Affordable (7)
    (("ease-of-use", "yes", "ease-of-use"), ("dremel-ideabuilder",)),
    (("ease-of-use", "yes", "build-volume", "yes", "no"), ("solidoodle-4",)),
    (
        ("ease-of-use", "yes", "build-volume", "yes", "yes", "yes"),
        ("solidoodle-workbench",),
    ),
    (
        ("ease-of-use", "yes", "build-volume", "yes", "yes", "no"),
        ("solidoodle-workbench-apprentice",),
    ),
    (
        ("ease-of-use", "yes", "build-volume", "no-or-dont-care", "yes"),
        ("xyzprinting-davinci-2-0",),
    ),
    (
        ("ease-of-use", "yes", "build-volume", "no-or-dont-care", "no", "cool"),
        ("xyzprinting-davinci-1-0-aio",),
    ),
    (
        ("ease-of-use", "yes", "build-volume", "no-or-dont-care", "no", "eh"),
        ("xyzprinting-davinci-1-0",),
    ),
    # Branch 3: Ease of Use — Not Affordable (6)
    (("ease-of-use", "no", "no"), ("makerbot-replicator-2",)),
    (("ease-of-use", "no", "yes", "thats-fine"), ("flashforge-creator",)),
    (
        ("ease-of-use", "no", "yes", "no-way", "no"),
        ("seemecnc-orion-delta", "airwolf-hdx", "leapfrog-creatr"),
    ),
    (
        ("ease-of-use", "no", "yes", "no-way", "yes", "cool"),
        ("3d-systems-cubepro-trio",),
    ),
    (
        ("ease-of-use", "no", "yes", "no-way", "yes", "eh", "yes"),
        ("leapfrog-creatr-xl",),
    ),
    (
        ("ease-of-use", "no", "yes", "no-way", "yes", "eh", "no"),
        ("leapfrog-creatr-hs",),
    ),
    # Branch 4: Big Build Volume (5)
    (("big-build-volume", "yes", "big"), ("rigidbot-big",)),
    (
        ("big-build-volume", "yes", "really-big", "assembled"),
        ("wanhao-duplicator-5",),
    ),
    (
        ("big-build-volume", "yes", "really-big", "kit"),
        ("seemecnc-rostock-max-v2",),
    ),
    (("big-build-volume", "no", "no"), ("makerbot-replicator-z18",)),
    (("big-build-volume", "no", "yes"), ("leapfrog-creatr-xl",)),
    # Branch 5: Portability (4)
    (("portability", "no"), ("makerbot-replicator-mini",)),
    (("portability", "yes", "foldable-and-battery-operable"), ("portabee-go",)),
    (
        ("portability", "yes", "lightweight-and-small", "more-materials"),
        ("deezmaker-bukito",),
    ),
    (
        ("portability", "yes", "lightweight-and-small", "portability"),
        ("printrbot-simple-metal",),
    ),
]


def test_exhaustive_tree_walk_and_resources() -> None:
    """Walk every single reachable path in CLIPS and confirm 100% resource coverage."""
    resources = ResourceBundle(RES_PATH)
    discovered: dict[tuple[str, ...], tuple[str, ...]] = {}

    def dfs(path: tuple[str, ...]) -> None:
        engine = ExpertSystemEngine(KB_PATH)
        for ans in path:
            state = engine.state
            assert state.kind == "question"
            assert resources.question_text(state.display_key)
            for opt in state.valid_answers:
                assert resources.option_label(state.display_key, opt)
            engine.submit_answer(ans)

        state = engine.state
        if state.kind == "conclusion":
            assert state.recommendations, f"No recommendations for path {path}"
            assert resources.conclusion_heading(state.display_key)
            assert resources.conclusion_description(state.display_key)
            for rec in state.recommendations:
                assert resources.recommendation_label(rec)
            discovered[path] = state.recommendations
            return

        assert state.kind == "question"
        assert resources.question_text(state.display_key)
        assert state.valid_answers, f"No valid answers for {state.display_key}"
        for opt in state.valid_answers:
            assert resources.option_label(state.display_key, opt)
            dfs(path + (opt,))

    dfs(())

    expected_map = dict(EXPECTED_PATHS)
    assert len(discovered) == 32
    assert discovered == expected_map


@pytest.mark.parametrize("answers,expected_models", EXPECTED_PATHS)
def test_individual_flowchart_path(
    answers: tuple[str, ...], expected_models: tuple[str, ...]
) -> None:
    engine = ExpertSystemEngine(KB_PATH)
    for answer in answers:
        assert engine.state.kind == "question"
        engine.submit_answer(answer)
    assert engine.state.kind == "conclusion"
    assert engine.state.recommendations == expected_models


def test_back_and_restart_navigation() -> None:
    engine = ExpertSystemEngine(KB_PATH)
    assert not engine.can_go_back

    engine.submit_answer("portability")
    assert engine.can_go_back
    engine.submit_answer("no")
    assert engine.state.kind == "conclusion"
    assert engine.state.recommendations == ("makerbot-replicator-mini",)

    engine.go_back()
    assert engine.state.kind == "question"
    assert engine.state.display_key == "ask-opposed-to-makerbot"
    engine.submit_answer("yes")
    engine.submit_answer("foldable-and-battery-operable")
    assert engine.state.recommendations == ("portabee-go",)

    engine.reset()
    assert not engine.can_go_back
    assert engine.state.display_key == "ask-primary-goal"


def test_clips_rubric_constraints() -> None:
    """Guard against static deffacts, salience abuse, and procedural branching in CLIPS."""
    content = KB_PATH.read_text(encoding="utf-8")
    code_only = "\n".join(line.split(";", 1)[0] for line in content.splitlines())

    assert "(deffacts" not in code_only, "Static deffacts are forbidden"
    assert "salience" not in code_only, "Salience should not be used to sequence dialog"
    assert not re.search(r"\(\s*if\b", code_only), "No procedural (if ...) in rule actions"
    assert not re.search(r"\(\s*while\b", code_only), "No procedural (while ...) in rule actions"
    assert not re.search(r"\(\s*loop-for-count\b", code_only), "No loop-for-count in rule actions"


def test_python_layer_has_no_domain_leakage() -> None:
    """Ensure Python source files contain zero domain printer names or question texts."""
    resources = ResourceBundle(RES_PATH)
    py_sources = "\n".join(
        p.read_text(encoding="utf-8") for p in (ROOT / "app").glob("*.py")
    ).lower()

    forbidden_domain_terms = [
        "ultimaker",
        "makerbot",
        "solidoodle",
        "leapfrog",
        "lulzbot",
        "deezmaker",
        "printrbot",
        "rigidbot",
        "extruder",
        "moddability",
        "portability",
        "affordability",
    ]
    for term in forbidden_domain_terms:
        assert term not in py_sources, f"Domain term '{term}' leaked into Python layer"

    assert resources.recommendation_label("ultimaker-2").lower() not in py_sources
