# 3D Printer Recommendation Expert System

A rule-based expert system built with **CLIPS** (`clipspy`) and a **Python (`tkinter` / `ttk`)** graphical interface that guides the user to a 3D printer recommendation.

## Authors

- Adam Marek (164182)
- Kacper Żmuda (164016)

## Environment & Key Library Versions

- **Python:** 3.12.16
- **CLIPS bindings:** `clipspy==1.0.6`
- **GUI:** `tkinter` / `ttk`
- **Testing:** `pytest`

## Running from Source

```bash
python3 -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python -m app.main
```

> **Linux note:** Ensure your Python installation includes `tkinter` (e.g. `python3-tk` on Debian/Ubuntu).

## Running Tests

```bash
pip install pytest
pytest -v
```

## Building a Standalone Executable

Using `PyInstaller` (keeping `knowledge_base/` and `resources/` external and editable alongside the executable):

```bash
pip install pyinstaller
pyinstaller --noconfirm --windowed --name printer-advisor \
  --add-data "knowledge_base:knowledge_base" \
  --add-data "resources:resources" \
  app/main.py
```
