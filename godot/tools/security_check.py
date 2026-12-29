#!/usr/bin/env python3
"""Small, conservative safety gate for the Godot project (stdlib only)."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
SCAN_ROOTS = [ROOT / "scripts", ROOT / "project.godot"]
SECRET_PATTERNS = [
    re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
    re.compile(r"\b(?:gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[0-9A-Z]{16})\b"),
    re.compile(r"""(?i)\b(?:api[_-]?key|client[_-]?secret|password|access[_-]?token)\s*[:=]\s*["'][^"'\s]{12,}["']"""),
]
RISKY_APIS = [
    re.compile(r"\bOS\.(?:execute|create_process)\s*\("),
    re.compile(r"\bJavaScriptBridge\.eval\s*\("),
    re.compile(r"\bExpression\.execute\s*\("),
]

def main() -> int:
    errors = []
    scanned = 0
    for root in SCAN_ROOTS:
        files = [root] if root.is_file() else sorted(root.rglob("*.gd"))
        for path in files:
            if not path.is_file():
                continue
            scanned += 1
            content = path.read_text(encoding="utf-8", errors="replace")
            rel = path.relative_to(ROOT)
            for number, line in enumerate(content.splitlines(), 1):
                for pattern in SECRET_PATTERNS:
                    if pattern.search(line):
                        errors.append(f"{rel}:{number}: possible hard-coded secret")
                for pattern in RISKY_APIS:
                    if pattern.search(line):
                        errors.append(f"{rel}:{number}: risky process/eval API requires review")

    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    for required in ("renderer/rendering_method.mobile=", 'accelerate=', 'brake=', 'steer_left=', 'steer_right='):
        if required not in project:
            errors.append(f"project.godot: missing cross-platform setting: {required}")

    if errors:
        print("SAFETY CHECK FAILED")
        print("\n".join(f"- {item}" for item in errors))
        return 1
    print(f"SAFETY CHECK PASSED: scanned {scanned} project files; no configured secret or high-risk API patterns found.")
    print("Note: this is a focused static gate, not a guarantee that the game is vulnerability-free.")
    return 0

if __name__ == "__main__":
    sys.exit(main())
