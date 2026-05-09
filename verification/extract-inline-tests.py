#!/usr/bin/env python3
"""Extract inline test programs from MORK-main/kernel/src/main.rs.

Each `const SPACE_EXPRS: &str = r#"..."#;` literal becomes a candidate
fixture pair. The script:
  1. Walks main.rs.
  2. Finds the enclosing fn name for each SPACE_EXPRS literal.
  3. Extracts the literal body verbatim.
  4. Runs mork run against the extracted .mm2 file.
  5. Captures the dump (lines after `result:`) as expected.yaml.

Usage:
  python3 verification/extract-inline-tests.py [--dry-run]
"""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path

# --- Patterns ------------------------------------------------------------

FN_RE = re.compile(r"^\s*fn\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\(")
SPACE_RE = re.compile(r"const\s+SPACE_EXPRS\s*:\s*&str\s*=\s*r#\"")
EXPECTED_RE = re.compile(r"const\s+(EXPECTED|WANT|DESIRED)[A-Z_]*\s*:\s*&str\s*=\s*r#\"")
ASSERT_EQ_RE = re.compile(r"assert_eq!\s*\(\s*res\s*,\s*r#\"")
ASSERT_CONTAINS_RE = re.compile(r"assert!\s*\(\s*res\.contains\s*\(\s*\"([^\"]+)\"")
END_RAW_RE = re.compile(r'"#\s*;')

# --- Suite classification -----------------------------------------------

# Heuristic: classify each inline test by the dominant feature it exercises.
# Order matters — first match wins.
SUITE_CLASSIFIERS = [
    ("T08-grounded-ffi", lambda body: "(pure" in body),
    ("T07-sources-sinks", lambda body: any(
        s in body for s in ["(BTM", "(ACT", "(O (U", "(O (AU", "(O (head",
                            "(O (count", "(O (sum", "(O (fsum",
                            "(O (and", "(O (hash", "(O (-", "(O (+"])),
    ("T11-priority-idioms", lambda body: any(
        s in body for s in ["MACRO_EXPAND", "(clocked", "(repeat",
                            "(exec (S ", "(IC ", "petri"])),
    ("T05-rewrite", lambda body: "(exec " in body),
    ("T04-spaces", lambda body: True),  # default
]


def extract_fixtures(main_rs: Path) -> list[dict]:
    """Walk main.rs, return list of {fn_name, body, line_no}."""
    text = main_rs.read_text(encoding="utf-8", errors="surrogateescape")
    lines = text.splitlines()
    fixtures = []
    cur_fn = None
    i = 0
    while i < len(lines):
        m = FN_RE.match(lines[i])
        if m:
            cur_fn = m.group(1)
        if SPACE_RE.search(lines[i]):
            start_line = i + 1  # 1-indexed
            # Body starts on next line; ends at line containing `"#;`.
            body_start = i + 1
            j = body_start
            while j < len(lines) and not END_RAW_RE.search(lines[j]):
                j += 1
            if j < len(lines):
                body_lines = lines[body_start:j]
                body = "\n".join(body_lines).strip("\n")
                fixtures.append({
                    "fn_name": cur_fn or f"unnamed_at_{start_line}",
                    "body": body,
                    "line": start_line,
                })
                i = j + 1
                continue
        i += 1
    return fixtures


def classify_suite(body: str) -> str:
    for suite, pred in SUITE_CLASSIFIERS:
        if pred(body):
            return suite
    return "T05-rewrite"


def run_mork(mork_bin: Path, mm2_path: Path) -> str | None:
    """Run mork run; return the dump (lines after `result:`), or None on error."""
    try:
        proc = subprocess.run(
            [str(mork_bin), "run", str(mm2_path)],
            capture_output=True,
            timeout=30,
            text=True,
        )
    except (subprocess.TimeoutExpired, FileNotFoundError):
        return None
    if proc.returncode != 0:
        return None
    out = proc.stdout
    marker = "\nresult:\n"
    idx = out.find(marker)
    if idx < 0:
        return None
    return out[idx + len(marker):]


def slug(name: str) -> str:
    return re.sub(r"[^a-z0-9-]+", "-", name.lower()).strip("-")


def write_fixture_pair(
    repo_root: Path,
    suite: str,
    serial: int,
    fn_name: str,
    body: str,
    dump: str | None,
    source_line: int,
):
    suite_dir = repo_root / "conformance" / suite
    suite_dir.mkdir(parents=True, exist_ok=True)
    name = f"{serial:03d}-{slug(fn_name)}"
    mm2_path = suite_dir / f"{name}.mm2"
    yaml_path = suite_dir / f"{name}.expected.yaml"

    mm2_text = (
        f"; Source: MORK-main/kernel/src/main.rs:{source_line} "
        f"(fn {fn_name})\n"
        ";; Extracted by verification/extract-inline-tests.py.\n"
        + body
        + "\n"
    )
    mm2_path.write_text(mm2_text, encoding="utf-8")

    if dump is None:
        # Stub fixture; harness will skip.
        yaml_text = (
            "final_space: |\n"
            "  ; STUB: regenerate by running mork.\n"
            'stdout: ""\n'
            "terminates: true\n"
            "profile: Kernel\n"
            "sub_profile: ST\n"
            "features: []\n"
            "tags: [extracted, stub]\n"
        )
    else:
        # Indent the dump for YAML block scalar.
        indented = "\n".join("  " + line for line in dump.splitlines() if line.strip())
        # Determine profile/features by suite
        if suite == "T08-grounded-ffi":
            profile, features = "Core", "[grounding]"
        elif suite == "T11-priority-idioms":
            profile, features = "Core", "[]"
        else:
            profile, features = "Kernel", "[]"
        yaml_text = (
            "final_space: |\n"
            f"{indented if indented else '  '}\n"
            'stdout: ""\n'
            "terminates: true\n"
            f"profile: {profile}\n"
            "sub_profile: ST\n"
            f"features: {features}\n"
            "tags: [extracted]\n"
        )
    yaml_path.write_text(yaml_text, encoding="utf-8")
    return mm2_path, yaml_path


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--dry-run", action="store_true", help="don't write files")
    ap.add_argument("--mork", default="/home/dylon/Workspace/f1r3fly.io/MORK-main/target/release/mork")
    ap.add_argument("--mork-main",
                    default="/home/dylon/Workspace/f1r3fly.io/MORK-main")
    args = ap.parse_args()

    repo_root = Path(__file__).resolve().parent.parent
    main_rs = Path(args.mork_main) / "kernel" / "src" / "main.rs"
    if not main_rs.exists():
        print(f"main.rs not found at {main_rs}", file=sys.stderr)
        return 1

    mork_bin = Path(args.mork)

    fixtures = extract_fixtures(main_rs)
    print(f"Found {len(fixtures)} inline test programs.")

    # Track per-suite serials, starting at 200 to avoid clobbering manual fixtures.
    serials: dict[str, int] = {}

    written = []
    skipped = []

    for f in fixtures:
        suite = classify_suite(f["body"])
        serials.setdefault(suite, 200)
        serials[suite] += 1

        # Write a temp .mm2 and run mork to capture dump.
        if not args.dry_run:
            tmp = repo_root / "conformance" / "_tmp.mm2"
            tmp.write_text(f["body"] + "\n", encoding="utf-8")
            dump = run_mork(mork_bin, tmp) if mork_bin.exists() else None
            tmp.unlink(missing_ok=True)
        else:
            dump = None

        if dump is None:
            skipped.append((suite, f["fn_name"]))
            continue

        if not args.dry_run:
            mm2_path, yaml_path = write_fixture_pair(
                repo_root, suite, serials[suite], f["fn_name"], f["body"],
                dump, f["line"],
            )
            written.append((suite, mm2_path.name))

    print(f"\nWrote {len(written)} fixtures, skipped {len(skipped)}.")
    print("\nWritten by suite:")
    counts: dict[str, int] = {}
    for suite, _ in written:
        counts[suite] = counts.get(suite, 0) + 1
    for suite, n in sorted(counts.items()):
        print(f"  {suite}: {n}")
    if skipped:
        print(f"\nSkipped (mork failed or produced no dump):")
        for suite, fn in skipped[:20]:
            print(f"  {suite}/{fn}")
        if len(skipped) > 20:
            print(f"  ... and {len(skipped) - 20} more")

    return 0


if __name__ == "__main__":
    sys.exit(main())
