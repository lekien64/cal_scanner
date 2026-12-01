#!/usr/bin/env python3
"""Audit Vietnamese food training coverage before Model 0.2 training."""
from __future__ import annotations

import argparse
import json
import zipfile
from collections import Counter
from pathlib import Path

import yaml

# Exact class names from the HoagMin dataset card, mapped only when the dish identity is unambiguous.
# 'Flattened green rice' is Cốm, not Cơm trắng, so it is intentionally not mapped.
SOURCE_CLASS_MAP = {
    "Steamed Rice Rolls": "banh_cuon",
    "Vietnamese pyramid rice dumpling": "banh_gio",
    "Grilled Pork Banh Mi": "banh_mi",
    "Hue-style Spicy Beef Noodle Soup": "bun_bo_hue",
    "Grilled Pork with Vermicelli": "bun_cha",
    "Vermicelli with Tofu": "bun_dau_mam_tom",
    "Grilled Pork Vermicelli": "bun_thit_nuong",
    "Pork Offal Porridge": "chao_long",
    "Broken Rice": "com_tam",
    "Fried Rice": "com_rang",
    "Beef Pho": "pho_bo",
    "Spring Rolls": "goi_cuon",
    "Sticky Rice": "xoi",
}


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--dataset-zip", required=True, type=Path)
    parser.add_argument("--taxonomy", type=Path, default=Path("ml/vietnamese_food_taxonomy.json"))
    parser.add_argument("--output", type=Path, default=Path("ml/output/data_audit.json"))
    args = parser.parse_args()

    taxonomy = json.loads(args.taxonomy.read_text(encoding="utf-8"))
    with zipfile.ZipFile(args.dataset_zip) as archive:
        yaml_paths = [name for name in archive.namelist() if name.endswith("/data.yaml") or name == "data.yaml"]
        if not yaml_paths:
            raise SystemExit("ERROR: dataset archive has no data.yaml")
        config_path = yaml_paths[0]
        config = yaml.safe_load(archive.read(config_path))
        names = config.get("names")
        if isinstance(names, dict):
            source_labels = [str(names[i] if i in names else names[str(i)]) for i in sorted(map(int, names))]
        elif isinstance(names, list):
            source_labels = [str(name) for name in names]
        else:
            raise SystemExit("ERROR: data.yaml has no supported class list")

        root = str(Path(config_path).parent)
        counts = {split: Counter() for split in ("train", "valid", "test")}
        images = {split: Counter() for split in ("train", "valid", "test")}
        for split in counts:
            prefix = f"{root}/{split}/labels/" if root != "." else f"{split}/labels/"
            for label_file in archive.namelist():
                if not label_file.startswith(prefix) or not label_file.endswith(".txt"):
                    continue
                try:
                    lines = archive.read(label_file).decode("utf-8").splitlines()
                except UnicodeDecodeError:
                    continue
                seen = set()
                for line in lines:
                    fields = line.split()
                    if not fields:
                        continue
                    class_index = int(float(fields[0]))
                    if 0 <= class_index < len(source_labels):
                        label = source_labels[class_index]
                        counts[split][label] += 1
                        seen.add(label)
                for label in seen:
                    images[split][label] += 1

    available = []
    missing = []
    for label in taxonomy["classes"]:
        source_name = next((name for name, canonical in SOURCE_CLASS_MAP.items() if canonical == label["id"]), None)
        train_count = images["train"].get(source_name, 0) if source_name else 0
        valid_count = images["valid"].get(source_name, 0) if source_name else 0
        test_count = images["test"].get(source_name, 0) if source_name else 0
        record = {
            "id": label["id"],
            "name": label["name"],
            "source_status": label["status"],
            "source_label": source_name,
            "train_images": train_count,
            "valid_images": valid_count,
            "test_images": test_count,
            "ready_for_training": bool(source_name and train_count >= taxonomy["policy"]["minimum_images_per_class_before_training"]),
        }
        (available if record["ready_for_training"] else missing).append(record)

    report = {
        "taxonomy_version": taxonomy["version"],
        "target_classes": taxonomy["target_class_count"],
        "ready_classes": len(available),
        "missing_or_not_cleared_classes": len(missing),
        "minimum_train_examples_per_class": taxonomy["policy"]["minimum_images_per_class_before_training"],
        "dataset_license": "CC-BY-4.0",
        "dataset_attribution": "HoagMin/Vietnamese_StreetFood_Dataset",
        "split_class_counts": {
            split: {label: count for label, count in sorted(counter.items())}
            for split, counter in counts.items()
        },
        "ready": available,
        "missing_or_not_cleared": missing,
        "release_gate": "BLOCKED" if missing else "READY",
        "note": "Do not train or publish a 50-class model until every class has enough licensed, provenance-tracked images and independent validation/test samples. Coverage counts are only a class-label inventory, not a legal rights audit.",
    }
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({
        "ready_classes": report["ready_classes"],
        "missing_or_not_cleared_classes": report["missing_or_not_cleared_classes"],
        "release_gate": report["release_gate"],
        "report": str(args.output),
    }, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
