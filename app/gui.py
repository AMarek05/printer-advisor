"""Domain-agnostic tkinter/ttk GUI for the CLIPS expert system."""

from __future__ import annotations

import json
import tkinter as tk
from pathlib import Path
from tkinter import messagebox, ttk
from typing import Any

from app.engine import DialogState, ExpertSystemEngine


class ResourceBundle:
    """Loads externalized UI strings, question texts, option labels, and conclusion names."""

    def __init__(self, path: Path) -> None:
        with Path(path).open("r", encoding="utf-8") as fh:
            self._data: dict[str, Any] = json.load(fh)

    def ui(self, key: str) -> str:
        return str(self._data["ui"][key])

    def question_text(self, display_key: str) -> str:
        return str(self._data["questions"][display_key]["text"])

    def option_label(self, display_key: str, option_symbol: str) -> str:
        return str(self._data["questions"][display_key]["options"][option_symbol])

    def conclusion_heading(self, display_key: str) -> str:
        return str(self._data["conclusions"][display_key]["heading"])

    def conclusion_description(self, display_key: str) -> str:
        return str(self._data["conclusions"][display_key]["description"])

    def recommendation_label(self, symbol: str) -> str:
        return str(self._data["recommendations"][symbol])


class ExpertSystemApp(tk.Tk):
    """Generic wizard-style ttk interface driven entirely by CLIPS `ui-state` facts."""

    BG_APP = "#f3f5f8"
    BG_CARD = "#ffffff"
    BG_ACCENT = "#eff6ff"
    BORDER = "#d8dee9"
    TEXT_PRIMARY = "#1e293b"
    TEXT_MUTED = "#475569"
    ACCENT = "#2563eb"

    def __init__(self, engine: ExpertSystemEngine, resources: ResourceBundle) -> None:
        super().__init__()
        self._engine = engine
        self._res = resources

        self._selected_var = tk.StringVar(value="")
        self._wrappable_labels: list[ttk.Label] = []

        self.title(self._res.ui("window_title"))
        self.geometry("720x580")
        self.minsize(580, 480)
        self.configure(bg=self.BG_APP)

        self._configure_styles()
        self._build_layout()
        self.bind("<Return>", self._on_return_key)
        self.bind("<Configure>", self._on_resize)

        self._render_state(self._engine.state)

    def _configure_styles(self) -> None:
        style = ttk.Style(self)
        available = style.theme_names()
        for preferred in ("vista", "aqua", "clam"):
            if preferred in available:
                style.theme_use(preferred)
                break

        style.configure("App.TFrame", background=self.BG_APP)
        style.configure("Card.TFrame", background=self.BG_CARD)
        style.configure("ResultItem.TFrame", background=self.BG_ACCENT)

        style.configure(
            "HeaderTitle.TLabel",
            background=self.BG_APP,
            foreground=self.TEXT_PRIMARY,
            font=("TkDefaultFont", 16, "bold"),
        )
        style.configure(
            "HeaderSub.TLabel",
            background=self.BG_APP,
            foreground=self.TEXT_MUTED,
            font=("TkDefaultFont", 10),
        )
        style.configure(
            "Badge.TLabel",
            background=self.BG_CARD,
            foreground=self.ACCENT,
            font=("TkDefaultFont", 9, "bold"),
        )
        style.configure(
            "Question.TLabel",
            background=self.BG_CARD,
            foreground=self.TEXT_PRIMARY,
            font=("TkDefaultFont", 13, "bold"),
        )
        style.configure(
            "Body.TLabel",
            background=self.BG_CARD,
            foreground=self.TEXT_MUTED,
            font=("TkDefaultFont", 10),
        )
        style.configure(
            "Option.TRadiobutton",
            background=self.BG_CARD,
            foreground=self.TEXT_PRIMARY,
            font=("TkDefaultFont", 11),
            padding=(6, 6),
        )
        style.map(
            "Option.TRadiobutton",
            background=[("active", self.BG_ACCENT)],
        )
        style.configure(
            "Recommendation.TLabel",
            background=self.BG_ACCENT,
            foreground=self.TEXT_PRIMARY,
            font=("TkDefaultFont", 13, "bold"),
        )
        style.configure(
            "SummaryHeading.TLabel",
            background=self.BG_CARD,
            foreground=self.TEXT_PRIMARY,
            font=("TkDefaultFont", 10, "bold"),
        )
        style.configure(
            "SummaryItem.TLabel",
            background=self.BG_CARD,
            foreground=self.TEXT_MUTED,
            font=("TkDefaultFont", 9),
        )
        style.configure("Action.TButton", font=("TkDefaultFont", 10), padding=(14, 7))
        style.configure("Primary.TButton", font=("TkDefaultFont", 10, "bold"), padding=(16, 7))

    def _build_layout(self) -> None:
        outer = ttk.Frame(self, style="App.TFrame", padding=(24, 20))
        outer.pack(fill="both", expand=True)

        header = ttk.Frame(outer, style="App.TFrame")
        header.pack(fill="x", pady=(0, 14))

        ttk.Label(
            header,
            text=self._res.ui("header_title"),
            style="HeaderTitle.TLabel",
        ).pack(anchor="w")
        ttk.Label(
            header,
            text=self._res.ui("header_subtitle"),
            style="HeaderSub.TLabel",
        ).pack(anchor="w", pady=(2, 0))

        card_border = tk.Frame(outer, bg=self.BORDER, padx=1, pady=1)
        card_border.pack(fill="both", expand=True)

        self._card = ttk.Frame(card_border, style="Card.TFrame", padding=(24, 20))
        self._card.pack(fill="both", expand=True)

        footer = ttk.Frame(outer, style="App.TFrame")
        footer.pack(fill="x", pady=(14, 0))

        self._back_btn = ttk.Button(
            footer,
            text=self._res.ui("back_button"),
            style="Action.TButton",
            command=self._handle_back,
        )
        self._back_btn.pack(side="left")

        self._restart_btn = ttk.Button(
            footer,
            text=self._res.ui("restart_button"),
            style="Action.TButton",
            command=self._handle_restart,
        )
        self._restart_btn.pack(side="left", padx=(8, 0))

        self._next_btn = ttk.Button(
            footer,
            text=self._res.ui("next_button"),
            style="Primary.TButton",
            command=self._handle_next,
        )
        self._next_btn.pack(side="right")

    def _clear_card(self) -> None:
        self._wrappable_labels.clear()
        for child in self._card.winfo_children():
            child.destroy()

    def _render_state(self, state: DialogState) -> None:
        self._clear_card()
        self._selected_var.set("")

        self._back_btn.state(["!disabled"] if self._engine.can_go_back else ["disabled"])

        if state.kind == "question":
            self._render_question(state)
            self._next_btn.pack(side="right")
        else:
            self._render_conclusion(state)
            self._next_btn.pack_forget()

        self._update_wraplength()

    def _render_question(self, state: DialogState) -> None:
        step_num = len(self._engine.history) + 1
        badge_text = self._res.ui("step_label").format(step=step_num)
        ttk.Label(self._card, text=badge_text, style="Badge.TLabel").pack(anchor="w")

        q_label = ttk.Label(
            self._card,
            text=self._res.question_text(state.display_key),
            style="Question.TLabel",
            justify="left",
        )
        q_label.pack(anchor="w", fill="x", pady=(6, 16))
        self._wrappable_labels.append(q_label)

        options_frame = ttk.Frame(self._card, style="Card.TFrame")
        options_frame.pack(fill="both", expand=True)

        for symbol in state.valid_answers:
            rb = ttk.Radiobutton(
                options_frame,
                text=self._res.option_label(state.display_key, symbol),
                value=symbol,
                variable=self._selected_var,
                style="Option.TRadiobutton",
            )
            rb.pack(anchor="w", fill="x", pady=3)

    def _render_conclusion(self, state: DialogState) -> None:
        ttk.Label(
            self._card,
            text=self._res.ui("conclusion_badge"),
            style="Badge.TLabel",
        ).pack(anchor="w")

        heading = ttk.Label(
            self._card,
            text=self._res.conclusion_heading(state.display_key),
            style="Question.TLabel",
            justify="left",
        )
        heading.pack(anchor="w", fill="x", pady=(6, 4))
        self._wrappable_labels.append(heading)

        desc = ttk.Label(
            self._card,
            text=self._res.conclusion_description(state.display_key),
            style="Body.TLabel",
            justify="left",
        )
        desc.pack(anchor="w", fill="x", pady=(0, 14))
        self._wrappable_labels.append(desc)

        results_container = ttk.Frame(self._card, style="Card.TFrame")
        results_container.pack(fill="x", pady=(0, 16))

        for symbol in state.recommendations:
            pill_border = tk.Frame(results_container, bg=self.ACCENT, padx=3, pady=0)
            pill_border.pack(fill="x", pady=4)
            pill = ttk.Frame(pill_border, style="ResultItem.TFrame", padding=(14, 10))
            pill.pack(fill="x")
            ttk.Label(
                pill,
                text=self._res.recommendation_label(symbol),
                style="Recommendation.TLabel",
            ).pack(anchor="w")

        if self._engine.history:
            ttk.Separator(self._card, orient="horizontal").pack(fill="x", pady=(4, 10))
            ttk.Label(
                self._card,
                text=self._res.ui("summary_heading"),
                style="SummaryHeading.TLabel",
            ).pack(anchor="w", pady=(0, 6))

            summary_frame = ttk.Frame(self._card, style="Card.TFrame")
            summary_frame.pack(fill="both", expand=True)

            for record in self._engine.history:
                q_text = self._res.question_text(record.display_key)
                a_text = self._res.option_label(record.display_key, record.value)
                row = ttk.Label(
                    summary_frame,
                    text=f"• {q_text}  →  {a_text}",
                    style="SummaryItem.TLabel",
                    justify="left",
                )
                row.pack(anchor="w", fill="x", pady=1)
                self._wrappable_labels.append(row)

    def _handle_next(self) -> None:
        if self._engine.state.kind != "question":
            return
        selected = self._selected_var.get()
        if not selected:
            messagebox.showwarning(
                self._res.ui("selection_required_title"),
                self._res.ui("selection_required_message"),
                parent=self,
            )
            return
        next_state = self._engine.submit_answer(selected)
        self._render_state(next_state)

    def _handle_back(self) -> None:
        prev_state = self._engine.go_back()
        self._render_state(prev_state)

    def _handle_restart(self) -> None:
        initial_state = self._engine.reset()
        self._render_state(initial_state)

    def _on_return_key(self, _event: tk.Event[tk.Misc]) -> None:
        if self._engine.state.kind == "question" and self._selected_var.get():
            self._handle_next()

    def _on_resize(self, _event: tk.Event[tk.Misc]) -> None:
        self._update_wraplength()

    def _update_wraplength(self) -> None:
        card_width = self._card.winfo_width()
        wrap = max(360, card_width - 52) if card_width > 100 else 560
        for label in self._wrappable_labels:
            label.configure(wraplength=wrap)
