from pathlib import Path

print("Script path:", Path(__file__).resolve())
print("First parent:", Path(__file__).resolve().parent)
print("Second parent:", Path(__file__).resolve().parent.parent)
print("Current directory:", Path.cwd())