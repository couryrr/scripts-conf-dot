#!/usr/bin/env python3
"""Combine shared VS Code settings with the Windows/WSL overrides."""
import json
import sys
from pathlib import Path

shared = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
overrides = json.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
shared.update(overrides)
print(json.dumps(shared, indent=4, ensure_ascii=False))
