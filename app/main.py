"""Entry point for the CLIPS 3D Printer Recommendation Expert System."""

from __future__ import annotations

import sys
from pathlib import Path

from app.engine import ExpertSystemEngine
from app.gui import ExpertSystemApp, ResourceBundle


def _resolve_asset(relative_path: str) -> Path:
    """Resolve external knowledge base / resource files in source and frozen builds."""
    candidates: list[Path] = []
    if getattr(sys, "frozen", False):
        candidates.append(Path(sys.executable).resolve().parent / relative_path)
        meipass = getattr(sys, "_MEIPASS", None)
        if meipass:
            candidates.append(Path(meipass) / relative_path)
    candidates.append(Path(__file__).resolve().parent.parent / relative_path)

    for candidate in candidates:
        if candidate.is_file():
            return candidate

    searched = ", ".join(str(p) for p in candidates)
    raise FileNotFoundError(f"Could not locate required file '{relative_path}'. Searched: {searched}")


def main() -> None:
    kb_path = _resolve_asset("knowledge_base/printers.clp")
    res_path = _resolve_asset("resources/en.json")

    engine = ExpertSystemEngine(kb_path)
    resources = ResourceBundle(res_path)

    app = ExpertSystemApp(engine, resources)
    app.mainloop()


if __name__ == "__main__":
    main()
