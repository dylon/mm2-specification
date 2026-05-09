#!/usr/bin/env python3
"""MM2 conformance harness.

Walks `conformance/TXX-*/` directories, runs each `.mm2` fixture through
`mork run`, captures the dump, and compares against `<fixture>.expected.yaml`
using `compare.py`.

Honors:
  - `--profile {Kernel,Core,Full}` — declared by the implementation.
  - `--features ...`              — declared feature gate set.
  - `--mork PATH`                 — path to the `mork` binary
                                    (default: `mork` on $PATH).
  - `--suite TXX`                 — restrict to one suite directory.
  - `--manifest PATH`             — load profile manifest (defaults to
                                    `conformance/profile-<profile>.yaml`).

Per-fixture YAML schema is in spec/20-conformance.md §20.5. Skipping rules
follow §18.2 F-GATE-DECL.
"""

from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path
from typing import Iterator

try:
    import yaml
except ImportError:
    sys.stderr.write(
        "run-conformance.py requires PyYAML. `pip install pyyaml`.\n"
    )
    sys.exit(2)

import compare


SPEC_PROFILES = ("Kernel", "Core", "Full")
PROFILE_SUITES: dict[str, list[str]] = {
    "Kernel": [
        "T01-lexical",
        "T02-syntax",
        "T03-byte-encoding",
        "T04-spaces",
        "T05-rewrite",
        "T06-scheduler",
        "T07-sources-sinks",
    ],
    "Core": [
        "T01-lexical",
        "T02-syntax",
        "T03-byte-encoding",
        "T04-spaces",
        "T05-rewrite",
        "T06-scheduler",
        "T07-sources-sinks",
        "T08-grounded-ffi",
        "T09-cli",
        "T10-bridges",
        "T11-priority-idioms",
    ],
    "Full": [
        "T01-lexical",
        "T02-syntax",
        "T03-byte-encoding",
        "T04-spaces",
        "T05-rewrite",
        "T06-scheduler",
        "T07-sources-sinks",
        "T08-grounded-ffi",
        "T09-cli",
        "T10-bridges",
        "T11-priority-idioms",
        "T12-feature-gates",
        "T13-concurrency",
    ],
}


def fixtures(suite_dir: Path) -> Iterator[Path]:
    for p in sorted(suite_dir.glob("*.mm2")):
        if p.with_suffix(".expected.yaml").exists():
            yield p


def expected_features(expected_yaml: Path) -> list[str]:
    doc = yaml.safe_load(expected_yaml.read_text(encoding="utf-8")) or {}
    return list(doc.get("features") or [])


def run_mork(mork: str, fixture: Path) -> tuple[bytes, bytes, int]:
    """Run mork and capture (stdout, stderr, exit_code).

    Uses `mork run <fixture>` and returns the dump on stdout. Failures (panic,
    nonzero exit) propagate; the comparator interprets them.
    """
    try:
        proc = subprocess.run(
            [mork, "run", str(fixture)],
            capture_output=True,
            timeout=30,
            check=False,
        )
        return proc.stdout, proc.stderr, proc.returncode
    except FileNotFoundError:
        return b"", b"mork binary not found", 127
    except subprocess.TimeoutExpired:
        return b"", b"mork timed out", 124


def manifest_path(repo_root: Path, profile: str) -> Path:
    name = f"profile-{profile.lower()}.yaml"
    return repo_root / "conformance" / name


def expected_failures_for(manifest_path: Path) -> set[str]:
    if not manifest_path.exists():
        return set()
    doc = yaml.safe_load(manifest_path.read_text(encoding="utf-8")) or {}
    return set(doc.get("expected_failures") or [])


def harness_one_fixture(
    fixture: Path,
    impl_features: set[str],
    expected_failures: set[str],
    mork: str,
) -> tuple[str, list[str]]:
    """Returns (status, diff_lines) where status ∈ {pass, fail, skip, xfail, xpass}."""
    expected_yaml = fixture.with_suffix(".expected.yaml")

    # Feature gating per F-GATE-DECL.
    fixture_features = set(expected_features(expected_yaml))
    if not fixture_features.issubset(impl_features):
        return "skip", [
            f"feature gate: needs {sorted(fixture_features)}, "
            f"impl has {sorted(impl_features)}"
        ]

    # Stub check (no expected final_space yet).
    if compare.is_stub_expected(expected_yaml.read_text(encoding="utf-8")):
        return "skip", ["stub: expected.yaml has no concrete final_space"]

    # Run mork.
    stdout, stderr, rc = run_mork(mork, fixture)
    expected = compare.parse_expected(expected_yaml.read_text(encoding="utf-8"))
    observed = compare.parse_observed(stdout)
    result = compare.compare(expected, observed)

    suite_test = fixture.parent.name + "/" + fixture.stem
    is_xfail = suite_test in expected_failures

    if result.ok and rc == 0:
        if is_xfail:
            return "xpass", []
        return "pass", []
    if is_xfail:
        return "xfail", []
    if rc != 0:
        return "fail", [f"mork exit code {rc}; stderr: {stderr[:300]!r}"]
    return "fail", result.diff_lines


def main(argv: list[str]) -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--profile", choices=SPEC_PROFILES, default="Kernel")
    ap.add_argument("--features", default="", help="comma-separated feature list")
    ap.add_argument("--mork", default="mork", help="path to mork binary")
    ap.add_argument("--suite", default="", help="restrict to one suite (e.g. T01)")
    ap.add_argument("--manifest", default="", help="profile manifest override")
    args = ap.parse_args(argv[1:])

    repo_root = Path(__file__).resolve().parent.parent
    impl_features = {f for f in args.features.split(",") if f}

    manifest = (
        Path(args.manifest)
        if args.manifest
        else manifest_path(repo_root, args.profile)
    )
    expected_fails = expected_failures_for(manifest)

    suites = PROFILE_SUITES[args.profile]
    if args.suite:
        suites = [s for s in suites if s.startswith(args.suite)]
        if not suites:
            print(
                f"--suite {args.suite!r} matched no suites required by "
                f"profile {args.profile}",
                file=sys.stderr,
            )
            return 2

    counters = {"pass": 0, "fail": 0, "skip": 0, "xfail": 0, "xpass": 0}

    for suite_name in suites:
        suite_dir = repo_root / "conformance" / suite_name
        if not suite_dir.exists():
            print(f"MISS {suite_name}: directory not present", file=sys.stderr)
            counters["fail"] += 1
            continue
        for fix in fixtures(suite_dir):
            status, diffs = harness_one_fixture(
                fix, impl_features, expected_fails, args.mork
            )
            counters[status] += 1
            label = status.upper()
            tag = f"{suite_name}/{fix.stem}"
            print(f"{label:6s} {tag}")
            for line in diffs[:20]:
                print(f"       {line}")

    print()
    print(
        "Summary: "
        f"{counters['pass']} pass, {counters['fail']} fail, "
        f"{counters['skip']} skip, {counters['xfail']} xfail, "
        f"{counters['xpass']} xpass."
    )
    if counters["fail"] > 0 or counters["xpass"] > 0:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
