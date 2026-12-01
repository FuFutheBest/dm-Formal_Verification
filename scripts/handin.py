#!/usr/bin/env python3
"""Create the submission archive (handin.zip) for CDM 2026 Lab 3.

Packages ONLY the whitelisted student files:
  Required:
    - examples/01-ubsan-bugfix/student_fix.h
    - examples/01-ubsan-bugfix/proof/Proof.v
    - examples/02-symbolic-branch/proof/Proof.v

Rejects symlinks and archives exceeding 8 MiB uncompressed.
Emits warnings (without blocking partial-credit submission) if any required file
is missing, incomplete (Admitted/admit/Axiom/TODO or unchanged student_fix.h),
contains forbidden constructs in student_fix.h, or resembles an API key/token.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path
from typing import List, Tuple
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "handin.zip"
MAX_SOURCE_BYTES = 8 * 1024 * 1024

REQUIRED_FILES: List[str] = [
    "examples/01-ubsan-bugfix/student_fix.h",
    "examples/01-ubsan-bugfix/proof/Proof.v",
    "examples/02-symbolic-branch/proof/Proof.v",
]

FIX_HEADER_REL = "examples/01-ubsan-bugfix/student_fix.h"

SECRET_PATTERNS: List[Tuple[str, re.Pattern[str]]] = [
    (
        "possible OpenAI/DeepSeek/Anthropic API key",
        re.compile(r"\bsk-[A-Za-z0-9_\-]{16,}"),
    ),
    ("possible Bearer token", re.compile(r"\bBearer\s+[A-Za-z0-9._\-]{12,}")),
    (
        "possible apiKey / secret assignment",
        re.compile(
            r"(?i)\b(?:api[_-]?key|access[_-]?token|cdm-api-key|DEEPSEEK_API_KEY|ANTHROPIC_API_KEY|OPENAI_API_KEY)\b"
        ),
    ),
]

INCOMPLETE_ROCQ_PATTERNS: List[Tuple[str, re.Pattern[str]]] = [
    ("Admitted.", re.compile(r"\bAdmitted\s*\.")),
    ("admit", re.compile(r"\badmit\b")),
    (
        "Axiom/Parameter/Conjecture",
        re.compile(r"(?m)^\s*(?:Axiom|Axioms|Parameter|Parameters|Conjecture)\b"),
    ),
]

FORBIDDEN_C_PATTERNS: List[Tuple[str, re.Pattern[str]]] = [
    ("inline assembly (asm/__asm)", re.compile(r"\b(?:__asm__|__asm|asm)\b")),
    ("ecall", re.compile(r"\becall\b")),
    (
        "preprocessor directive (#include/#define/#undef)",
        re.compile(r"(?:#|%\:|\?\?=)\s*(?:include|define|undef)\b"),
    ),
    ("__builtin_trap", re.compile(r"\b__builtin_trap\b")),
    ("__builtin_unreachable", re.compile(r"\b__builtin_unreachable\b")),
    ("_start", re.compile(r"\b_start\b")),
    ("sys_exit", re.compile(r"\bsys_exit\b")),
]

# The release's student_fix.h, with comments and whitespace removed.  If the
# submitted file still matches it, the student has not attempted the fix.
RELEASE_FIX_HEADER_NORMALIZED = (
    "staticinlineintsafe_div(intx,inty){if(y==0)return0;returnx/y;}"
    "staticinlineintsafe_mod(intx,inty){if(y==0)returnx;returnx%y;}"
    "staticinlineintsafe_abs(intx){if(x<0)return-x;returnx;}"
)


def strip_rocq_comments(src: str) -> str:
    out: List[str] = []
    i = 0
    n = len(src)
    depth = 0
    in_str = False
    while i < n:
        if in_str:
            ch = src[i]
            if depth == 0:
                out.append(ch)
            if ch == '"' and i + 1 < n and src[i + 1] == '"':
                if depth == 0:
                    out.append('"')
                i += 2
                continue
            if ch == '"':
                in_str = False
            i += 1
            continue
        if src[i : i + 2] == "(*":
            depth += 1
            i += 2
            continue
        if depth > 0 and src[i : i + 2] == "*)":
            depth -= 1
            i += 2
            continue
        if depth == 0:
            if src[i] == '"':
                in_str = True
            out.append(src[i])
        elif src[i] == "\n":
            out.append("\n")
        i += 1
    return "".join(out)


def strip_c_comments(src: str) -> str:
    out: List[str] = []
    i = 0
    n = len(src)
    in_line = False
    in_block = False
    in_str: str | None = None
    while i < n:
        ch = src[i]
        nxt = src[i + 1] if i + 1 < n else ""
        if in_line:
            if ch == "\n":
                in_line = False
                out.append("\n")
            i += 1
            continue
        if in_block:
            if ch == "*" and nxt == "/":
                in_block = False
                out.append(" ")
                i += 2
            else:
                if ch == "\n":
                    out.append("\n")
                i += 1
            continue
        if in_str is not None:
            out.append(ch)
            if ch == "\\" and i + 1 < n:
                out.append(nxt)
                i += 2
                continue
            if ch == in_str:
                in_str = None
            i += 1
            continue
        if ch == "/" and nxt == "/":
            in_line = True
            i += 2
            continue
        if ch == "/" and nxt == "*":
            in_block = True
            i += 2
            continue
        if ch in ('"', "'"):
            in_str = ch
            out.append(ch)
            i += 1
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def check_secrets(rel: str, text: str) -> List[str]:
    warnings: List[str] = []
    for label, pat in SECRET_PATTERNS:
        if pat.search(text):
            warnings.append(
                f"{rel}: WARNING — {label} detected. Never include API keys or tokens in submissions."
            )
    return warnings


def check_rocq_warnings(rel: str, text: str) -> List[str]:
    warnings: List[str] = []
    cleaned = strip_rocq_comments(text)
    for label, pat in INCOMPLETE_ROCQ_PATTERNS:
        if pat.search(cleaned):
            warnings.append(
                f"{rel}: contains '{label}' (grader will reject incomplete proofs)"
            )
    if re.search(r"\bTODO\b", text):
        warnings.append(f"{rel}: still contains 'TODO'")
    warnings.extend(check_secrets(rel, text))
    return warnings


def check_fix_header_warnings(rel: str, text: str) -> List[str]:
    warnings: List[str] = []
    cleaned = strip_c_comments(text)
    for label, pat in FORBIDDEN_C_PATTERNS:
        if pat.search(cleaned):
            warnings.append(
                f"{rel}: contains forbidden construct '{label}' (grader will reject this file)"
            )
    if re.sub(r"\s+", "", cleaned) == RELEASE_FIX_HEADER_NORMALIZED:
        warnings.append(
            f"{rel}: appears unchanged from the release (still contains undefined behavior)"
        )
    warnings.extend(check_secrets(rel, text))
    return warnings


def main() -> int:
    to_pack: List[Tuple[str, Path, bool]] = []  # (rel, path, is_optional)
    warnings: List[str] = []

    for rel in REQUIRED_FILES:
        path = ROOT / rel
        if path.is_symlink():
            print(f"ERROR: symlink is not accepted: {rel}", file=sys.stderr)
            return 1
        if not path.exists():
            warnings.append(
                f"{rel}: required file is missing (skipped from handin.zip)"
            )
            continue
        if not path.is_file():
            print(f"ERROR: expected regular file: {rel}", file=sys.stderr)
            return 1
        to_pack.append((rel, path, False))

    if not to_pack:
        print(
            "ERROR: none of the submission files exist; refusing to create empty handin.zip.",
            file=sys.stderr,
        )
        return 1

    total_bytes = sum(p.stat().st_size for _, p, _ in to_pack)
    if total_bytes > MAX_SOURCE_BYTES:
        print(
            f"ERROR: total submission size ({total_bytes} bytes) exceeds 8 MiB limit.",
            file=sys.stderr,
        )
        return 1

    for rel, path, is_optional in to_pack:
        try:
            text = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            warnings.append(
                f"{rel}: not valid UTF-8 text (grader requires UTF-8 source)"
            )
            continue

        if rel == FIX_HEADER_REL:
            warnings.extend(check_fix_header_warnings(rel, text))
        else:
            warnings.extend(check_rocq_warnings(rel, text))

    if OUTPUT.exists():
        OUTPUT.unlink()

    with ZipFile(OUTPUT, "w", compression=ZIP_DEFLATED) as archive:
        for rel, path, _ in to_pack:
            archive.write(path, rel)

    print(
        f"Created {OUTPUT.name} ({OUTPUT.stat().st_size} bytes) with {len(to_pack)} file(s):"
    )
    with ZipFile(OUTPUT, "r") as archive:
        for info in archive.infolist():
            print(f"  {info.filename}  ({info.file_size} bytes)")

    if warnings:
        print("\nWarnings:", file=sys.stderr)
        for w in warnings:
            print(f"  - {w}", file=sys.stderr)

    print(
        "\nBefore uploading handin.zip, run 'make grade' and confirm no API key or personal token is included."
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
