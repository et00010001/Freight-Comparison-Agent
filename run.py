"""Freight Comparison Agent - One-click launcher"""

import os
import sys
import webbrowser
import subprocess

PROJECT_DIR = os.path.dirname(os.path.abspath(__file__))
BACKEND_DIR = os.path.join(PROJECT_DIR, "backend")
STATIC_DIR = os.path.join(BACKEND_DIR, "static")
INDEX_HTML = os.path.join(STATIC_DIR, "index.html")

VENV_PYTHON = os.path.join(PROJECT_DIR, ".venv", "Scripts", "python.exe")


def main():
    # Check virtual environment
    if not os.path.exists(VENV_PYTHON):
        print("=" * 60)
        print("  Virtual environment (.venv) not found")
        print("  Please run setup.bat first")
        print("=" * 60)
        sys.exit(1)

    # Check frontend build
    if not os.path.exists(INDEX_HTML):
        print("=" * 60)
        print("  Frontend static files not found (backend/static/index.html)")
        print("  Please run setup.bat or:")
        print("    cd frontend && npm run build")
        print("=" * 60)
        sys.exit(1)

    # Launch
    print("=" * 60)
    print("  Freight Comparison Agent")
    print("  http://localhost:8000")
    print("=" * 60)
    print()

    webbrowser.open("http://localhost:8000")

    subprocess.run(
        [VENV_PYTHON, "-m", "uvicorn", "main:app",
         "--host", "0.0.0.0", "--port", "8000"],
        cwd=BACKEND_DIR,
    )


if __name__ == "__main__":
    main()
