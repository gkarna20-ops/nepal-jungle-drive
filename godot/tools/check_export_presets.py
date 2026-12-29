#!/usr/bin/env python3
"""Validate the Android and Windows Godot export presets."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
path = ROOT / "export_presets.cfg"
if not path.is_file():
    print("FAIL: godot/export_presets.cfg is missing")
    sys.exit(1)

text = path.read_text(encoding="utf-8")
required = [
    'name="Windows Desktop"',
    'platform="Windows Desktop"',
    'name="Android"',
    'platform="Android"',
    'architectures/arm64-v8a=true',
    'package/unique_name="com.ganeshkarna.nepaljungledrive"',
    'screen/immersive_mode=true',
    'permissions/internet=false',
]
missing = [item for item in required if item not in text]
if missing:
    print("EXPORT PRESET CHECK FAILED:")
    for item in missing:
        print(f"- Missing: {item}")
    sys.exit(1)

if "architectures/armeabi-v7a=true" in text:
    print("WARNING: ARMv7 is enabled; APK will be larger.")
print("EXPORT PRESET CHECK PASSED: Windows x64 and Android ARM64 presets are present.")
