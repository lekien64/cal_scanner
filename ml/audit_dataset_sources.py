#!/usr/bin/env python3
"""Validate dataset registry policy before any public model training."""
from __future__ import annotations
import argparse
import json
from pathlib import Path

APPROVED = "approved_with_attribution"

def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--registry", type=Path, default=Path("ml/dataset_sources.json"))
    parser.add_argument("--output", type=Path, default=Path("ml/output/dataset_sources_audit.json"))
    args = parser.parse_args()
    registry = json.loads(args.registry.read_text(encoding="utf-8"))
    rows = []
    for source in registry.get("sources", []):
        status = source.get("review_status", "missing")
        release_flag = bool(source.get("public_model_release_allowed", False))
        consistent = (status == APPROVED and release_flag and source.get("training_allowed") is True)
        rows.append({
            "id": source.get("id"),
            "name": source.get("name"),
            "declared_license": source.get("declared_license"),
            "review_status": status,
            "training_allowed": bool(source.get("training_allowed", False)),
            "public_model_release_allowed": release_flag,
            "policy_consistent": consistent if release_flag else True,
            "conditions": source.get("conditions", []),
        })
    inconsistent = [row for row in rows if not row["policy_consistent"]]
    report = {
        "registry_version": registry.get("version"),
        "project_policy": registry.get("project_policy"),
        "sources_total": len(rows),
        "sources_approved_for_public_noncommercial_release": sum(
            row["public_model_release_allowed"] and row["policy_consistent"] for row in rows
        ),
        "sources_pending_or_excluded": sum(not row["public_model_release_allowed"] for row in rows),
        "policy_errors": inconsistent,
        "sources": rows,
        "status": "PASS" if not inconsistent else "BLOCKED",
        "note": "PASS means registry flags are internally consistent, not that legal rights have been independently certified."
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({
        "sources_total": report["sources_total"],
        "approved_for_public_release": report["sources_approved_for_public_noncommercial_release"],
        "pending_or_excluded": report["sources_pending_or_excluded"],
        "status": report["status"],
        "report": str(args.output)
    }, ensure_ascii=False, indent=2))

if __name__ == "__main__":
    main()
