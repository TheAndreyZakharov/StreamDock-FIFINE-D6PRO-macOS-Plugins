#!/usr/bin/env python3
"""Compatibility entry point for the shared D6 icon generator."""
import subprocess
import sys
from pathlib import Path

generator = Path(__file__).resolve().parents[2] / 'scripts' / 'generate-icons.py'
subprocess.run([sys.executable, str(generator), 'rgb', *sys.argv[1:]], check=True)
