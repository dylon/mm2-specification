"""Canonical-text comparator for MM2 conformance.

Parses an `.expected.yaml` file (per spec/20-conformance.md §20.5) and the
observed output of `mork run`, normalizes both to canonical lex byte order
over their final-space lines, and produces a structured diff.

The "lex byte order" is the same total order used by the kernel's
read-zipper traversal: shorter strings precede their proper extensions;
otherwise, byte-by-byte u8 comparison.
"""

from __future__ import annotations

import sys
from dataclasses import dataclass
from pathlib import Path

try:
    import yaml
except ImportError:
    sys.stderr.write(
        "compare.py requires PyYAML. `pip install pyyaml` (or use a venv).\n"
    )
    sys.exit(2)


@dataclass
class Observation:
    final_space: list[bytes]
    stdout: bytes
    terminates: bool
    profile: str
    sub_profile: str
    features: list[str]


def lex_sort_atoms(text: str) -> list[bytes]:
    """Split a final_space block into one byte sequence per non-empty line and sort."""
    lines = []
    for raw in text.splitlines():
        # Drop leading/trailing whitespace per line; allow comments.
        b = raw.encode("utf-8", errors="surrogateescape").lstrip()
        if not b:
            continue
        if b.startswith(b";"):
            continue
        lines.append(raw.rstrip().encode("utf-8", errors="surrogateescape"))
    lines.sort()
    return lines


def parse_expected(yaml_text: str) -> Observation:
    doc = yaml.safe_load(yaml_text) or {}
    return Observation(
        final_space=lex_sort_atoms(doc.get("final_space") or ""),
        stdout=(doc.get("stdout") or "").encode("utf-8", errors="surrogateescape"),
        terminates=bool(doc.get("terminates", True)),
        profile=str(doc.get("profile") or "Kernel"),
        sub_profile=str(doc.get("sub_profile") or "ST"),
        features=list(doc.get("features") or []),
    )


def parse_observed(stdout: bytes) -> Observation:
    """Parse mork's stdout. mork prints diagnostic lines, then a `result:`
    marker, then the final-space dump. We strip everything up to and
    including `result:`."""
    text = stdout.decode("utf-8", errors="surrogateescape")
    marker = "\nresult:\n"
    idx = text.find(marker)
    if idx >= 0:
        dump = text[idx + len(marker) :]
    else:
        # Fallback for impls that don't emit the marker.
        dump = text
    return Observation(
        final_space=lex_sort_atoms(dump),
        stdout=b"",
        terminates=True,
        profile="Kernel",
        sub_profile="ST",
        features=[],
    )


@dataclass
class CompareResult:
    ok: bool
    diff_lines: list[str]


def diff_atom_lists(expected: list[bytes], observed: list[bytes]) -> list[str]:
    diffs: list[str] = []
    e_set = set(expected)
    o_set = set(observed)
    for atom in expected:
        if atom not in o_set:
            diffs.append(f"-{atom.decode('utf-8', errors='surrogateescape')}")
    for atom in observed:
        if atom not in e_set:
            diffs.append(f"+{atom.decode('utf-8', errors='surrogateescape')}")
    return diffs


def compare(expected: Observation, observed: Observation) -> CompareResult:
    diffs: list[str] = []
    if expected.final_space != observed.final_space:
        diffs.extend(diff_atom_lists(expected.final_space, observed.final_space))
    if expected.stdout != observed.stdout:
        diffs.append(
            f"stdout differ: expected {expected.stdout!r}, got {observed.stdout!r}"
        )
    if expected.terminates != observed.terminates:
        diffs.append(
            f"terminates differ: expected {expected.terminates}, got {observed.terminates}"
        )
    return CompareResult(ok=not diffs, diff_lines=diffs)


def is_stub_expected(yaml_text: str) -> bool:
    """A fixture's expected.yaml is a STUB if its `tags:` list contains
    "stub" OR its final_space block contains only comment lines.

    An EMPTY final_space (terminates: true with zero atoms) is a
    legitimate expected state, NOT a stub.
    """
    doc = yaml.safe_load(yaml_text) or {}
    if "stub" in (doc.get("tags") or []):
        return True
    fs = doc.get("final_space")
    if fs is None:
        return False
    if isinstance(fs, str):
        # Empty string final_space is a legitimate empty-space expectation,
        # NOT a stub.
        if fs == "":
            return False
        # Check for "all-comment" stub pattern.
        non_comment_seen = False
        for line in fs.splitlines():
            stripped = line.strip()
            if stripped and not stripped.startswith(";"):
                non_comment_seen = True
                break
        return not non_comment_seen
    return False


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        print("usage: compare.py <expected.yaml> <observed.txt>", file=sys.stderr)
        return 2
    expected_path = Path(argv[1])
    observed_path = Path(argv[2])
    expected_text = expected_path.read_text(encoding="utf-8")
    observed_bytes = observed_path.read_bytes()

    if is_stub_expected(expected_text):
        print(f"SKIP {expected_path}: stub")
        return 77  # autotools convention

    expected = parse_expected(expected_text)
    observed = parse_observed(observed_bytes)
    result = compare(expected, observed)

    if result.ok:
        print(f"PASS {expected_path}")
        return 0
    print(f"FAIL {expected_path}")
    for line in result.diff_lines:
        print(f"  {line}")
    return 1


if __name__ == "__main__":
    sys.exit(main(sys.argv))
