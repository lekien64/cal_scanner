#!/usr/bin/env python3
"""Train a Vietnamese-food image classifier from the CC BY 4.0 YOLO archive."""
from __future__ import annotations

import argparse
import hashlib
import json
import random
import shutil
import zipfile
from pathlib import Path

import numpy as np
import tensorflow as tf
import yaml
from PIL import Image

IMAGE_SIZE = 224
SEED = 42
ATTRIBUTION = (
    "Vietnamese Street Food Dataset by HoagMin, "
    "https://huggingface.co/datasets/HoagMin/Vietnamese_StreetFood_Dataset, CC BY 4.0"
)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def prepare_crops(archive: Path, work: Path) -> list[str]:
    extracted = work / "source"
    extracted.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(archive) as bundle:
        bundle.extractall(extracted)

    yaml_files = list(extracted.rglob("data.yaml"))
    if not yaml_files:
        raise RuntimeError("Không tìm thấy data.yaml trong bộ dữ liệu YOLO.")
    config_path = yaml_files[0]
    config = yaml.safe_load(config_path.read_text(encoding="utf-8"))
    names = config.get("names")
    if isinstance(names, dict):
        labels = [names[i] for i in sorted(names)]
    elif isinstance(names, list):
        labels = names
    else:
        raise RuntimeError("data.yaml không có danh sách tên lớp hợp lệ.")

    root = config_path.parent
    for split in ("train", "valid", "test"):
        image_dir = root / split / "images"
        label_dir = root / split / "labels"
        if not image_dir.exists() or not label_dir.exists():
            raise RuntimeError(f"Thiếu thư mục ảnh/nhãn của tập {split}.")
        for image_path in image_dir.iterdir():
            if image_path.suffix.lower() not in {".jpg", ".jpeg", ".png", ".webp"}:
                continue
            label_path = label_dir / f"{image_path.stem}.txt"
            if not label_path.exists():
                continue
            try:
                with Image.open(image_path) as source:
                    image = source.convert("RGB")
                    width, height = image.size
                    for index, line in enumerate(label_path.read_text().splitlines()):
                        parts = line.split()
                        if len(parts) < 5:
                            continue
                        class_id = int(float(parts[0]))
                        if class_id < 0 or class_id >= len(labels):
                            continue
                        cx, cy, bw, bh = map(float, parts[1:5])
                        left = max(0, int((cx - bw / 2) * width))
                        top = max(0, int((cy - bh / 2) * height))
                        right = min(width, int((cx + bw / 2) * width))
                        bottom = min(height, int((cy + bh / 2) * height))
                        if right <= left or bottom <= top:
                            continue
                        crop = image.crop((left, top, right, bottom))
                        destination = work / "crops" / split / str(labels[class_id])
                        destination.mkdir(parents=True, exist_ok=True)
                        crop.save(destination / f"{image_path.stem}_{index}.jpg", quality=94)
            except Exception as error:
                print(f"Skip {image_path}: {error}")
    return [str(label) for label in labels]


def make_dataset(directory: Path, labels: list[str], shuffle: bool):
    dataset = tf.keras.utils.image_dataset_from_directory(
        directory,
        labels="inferred",
        label_mode="int",
        class_names=labels,
        image_size=(IMAGE_SIZE, IMAGE_SIZE),
        batch_size=32,
        shuffle=shuffle,
        seed=SEED,
    )
    return dataset.prefetch(tf.data.AUTOTUNE)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dataset-zip", required=True, type=Path)
    parser.add_argument("--output-dir", type=Path, default=Path("output"))
    parser.add_argument("--epochs", type=int, default=12)
    args = parser.parse_args()

    random.seed(SEED)
    np.random.seed(SEED)
    tf.random.set_seed(SEED)
    work = Path("work")
    if work.exists():
        shutil.rmtree(work)
    work.mkdir(parents=True)
    labels = prepare_crops(args.dataset_zip, work)

    train = make_dataset(work / "crops" / "train", labels, True)
    valid = make_dataset(work / "crops" / "valid", labels, False)
    test = make_dataset(work / "crops" / "test", labels, False)

    backbone = tf.keras.applications.MobileNetV3Small(
        input_shape=(IMAGE_SIZE, IMAGE_SIZE, 3),
        include_top=False,
        weights="imagenet",
        include_preprocessing=True,
    )
    backbone.trainable = False
    inputs = tf.keras.Input(shape=(IMAGE_SIZE, IMAGE_SIZE, 3), name="image")
    x = backbone(inputs, training=False)
    x = tf.keras.layers.GlobalAveragePooling2D()(x)
    x = tf.keras.layers.Dropout(0.25)(x)
    outputs = tf.keras.layers.Dense(len(labels), activation="softmax", name="probabilities")(x)
    model = tf.keras.Model(inputs, outputs)
    model.compile(
        optimizer=tf.keras.optimizers.Adam(learning_rate=1e-3),
        loss="sparse_categorical_crossentropy",
        metrics=["accuracy"],
    )
    model.fit(train, validation_data=valid, epochs=args.epochs)
    test_metrics = model.evaluate(test, return_dict=True)

    args.output_dir.mkdir(parents=True, exist_ok=True)
    # Export through SavedModel to avoid the Keras 3 -> TFLite MLIR converter crash.
    saved_model_dir = args.output_dir / "saved_model"
    model.export(saved_model_dir)
    converter = tf.lite.TFLiteConverter.from_saved_model(str(saved_model_dir))
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    converter.target_spec.supported_ops = [
        tf.lite.OpsSet.TFLITE_BUILTINS,
        tf.lite.OpsSet.SELECT_TF_OPS,
    ]
    tflite = converter.convert()
    model_path = args.output_dir / "model.tflite"
    model_path.write_bytes(tflite)

    manifest = {
        "version": "vn-food-0.1.0",
        "input": {"width": IMAGE_SIZE, "height": IMAGE_SIZE, "channels": 3, "dtype": "float32", "scale": "0_to_255"},
        "output": {"type": "softmax", "labels": labels},
        "labels": labels,
        "model_file": "model.tflite",
        "sha256": sha256(model_path),
        "attribution": ATTRIBUTION,
        "license": "CC-BY-4.0",
        "test_metrics": {key: float(value) for key, value in test_metrics.items()},
        "warning": "Food class probabilities are not portion-size or calorie measurements.",
    }
    (args.output_dir / "manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2), encoding="utf-8"
    )
    print(json.dumps(test_metrics, indent=2))


if __name__ == "__main__":
    main()
