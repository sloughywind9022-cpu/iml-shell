# M5.3 — Release candidate evidence
The release review script aggregates evidence but **never releases**. It runs no compositor, build, install, sign, tag or publish commands. Run from full checkout.

## Draft while runtime is deferred
```fish
set ev (mktemp -d "$HOME/iml-m53-evidence.XXXXXX")
python3 tests/wallpaper_library_contract.py; and \
    python3 tests/vm_acceptance_contract.py; and \
    python3 tests/rc_gate_contract.py; and \
    python3 tests/release_gate.py --report "$ev/static.json"; and \
    python3 tests/rc_gate.py review --static-report "$ev/static.json" --output "$ev/rc-draft.json"
```
Exit 0 in draft mode means report generated from a valid static freeze, not release readiness. Source blockers (including missing license/metadata/native source) are carried forward. Changing any fingerprinted source invalidates static evidence and requires new reports. Output paths refuse overwrite. Reports are local files; inspect before sharing.

## Final review after VM testing (not now)
Complete owner licensing/provenance metadata from M5.1 before producing an official candidate, then rerun static gate and VM phases **against the same exact source fingerprint and package artifact**. Use the actual candidate package created by the audited M5.1 release recipe, not a previous development package. Manual acceptance requires evidence from actual runtime, native build, supported hardware and package lifecycle. N/A entries require reasoning and remain pending for final review (scoped support must be reviewed separately).
```fish
# pkg = exact candidate package; static = fresh static.json; ev = VM evidence directory.
python3 tests/rc_gate.py manual-template \
    --static-report "$static" --package "$pkg" --output "$ev/manual.json"
```
Edit manual.json outside the source tree. The template contains all runtime/release gates in PENDING. Record a human reviewer, evidence references and notes for each tested gate, and list open blockers. Mark review_completed true only after actual review. Do not change the source/package identifiers. Evidence references are human-provided, not independently inspected by this tool.

```fish
python3 tests/rc_gate.py review --require-ready \
    --static-report "$static" --package "$pkg" \
    --vm-reports "$ev/preinstall.json" "$ev/installed.json" "$ev/runtime.json" "$ev/removed.json" \
    --manual "$ev/manual.json" --output "$ev/rc-final.json"
```
- Exit 0: READY_FOR_OWNER_REVIEW (all automated and manual gates pass, no reported blockers); not release approval.
- Exit 1: invalid/stale/incompatible evidence or I/O error.
- Exit 2: BLOCKED/PENDING in require-ready mode.

The script verifies report shape, static fingerprint, package SHA-256 binding, VM phase comparison, manual gate coverage and metadata checks. It cannot verify a human's evidence references, prove package provenance from hash alone, establish ABI compatibility, validate legal permissions, or certify untested hardware. No public release until owner verifies the actual artifact and notices, reviews every applicable test and outstanding regression, selects version/licensing, and explicitly approves a release. Keep actual runtime reports and artifact locally; no credentials or private settings in release archives.
