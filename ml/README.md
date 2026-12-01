# Vietnamese Food AI training

This folder contains the reproducible first-stage training pipeline for Cal Scanner VN.

## Dataset
The initial training source is HoagMin/Vietnamese_StreetFood_Dataset on Hugging Face.
It contains about 3,500 images across 14 Vietnamese street-food classes and is marked
CC BY 4.0 by its publisher. Keep the dataset attribution and license with every model
release.

## Product and distribution policy
Cal Scanner VN is intended to remain free of charge and non-commercial. The project does
not plan to charge for downloads, features or AI access, and does not plan to show ads or
include in-app purchases. This product decision does not override third-party licenses.
Non-commercial datasets may be evaluated for research and model training only after
checking the exact terms for training, adaptation and distribution of the resulting model.
CC BY-NC-SA and other ShareAlike licenses require a separate compatibility review before
any weights or derived artifacts are published. Keep source-level provenance and required
attribution. If rights are unclear, do not include the material in a public release.

The source archive uses YOLO detection labels. The training script crops each annotated
food bounding box and preserves the publisher's train/valid/test split.

## Train
Use Python 3.11 in a machine with TensorFlow CPU support:

```bash
pip install -r requirements.txt
python train.py --dataset-zip Vietnamese_StreetFood_14Class.zip --output-dir output
```

Outputs:
- `model.tflite`: quantized, on-device image classifier
- `manifest.json`: model version, input contract, class labels, SHA-256 and attribution

The first model is a baseline, not a claim of production accuracy. Evaluate the held-out
test split and inspect per-class precision/recall before publishing it to the public app.
A classification label does not estimate portion size. Calorie and macro estimation must
be a separate, explicitly approximate nutrition lookup step.


## Model 0.2: 50-dish Vietnamese taxonomy

The canonical 50-class taxonomy is maintained in `vietnamese_food_taxonomy.json`. Candidate dataset sources and their current rights-review status are tracked in `dataset_sources.json`.
It includes Vietnamese display names, aliases, source readiness and a public-release
license gate. The first CC BY 4.0 corpus currently covers 14 of these classes.

### Data admission rules

- Only admit images with a verifiable license compatible with the intended public model.
- Keep per-image source URL, creator, license identifier, attribution and source image ID.
- Do not automatically exclude a dataset solely because it has a NonCommercial condition: this project is non-commercial, but each CC BY-NC source still needs a documented review covering training, adaptation and distribution of model weights. Keep unapproved sources out of release training.
- Treat CC BY-NC-SA / other ShareAlike sources as a separate license-compatibility review; do not publish derived weights until obligations are understood.
- Exclude research-only sources whose terms do not permit the intended use, private/all-rights-reserved material and unknown-license images.
- Split by original image/source group before augmentation to prevent leakage.
- Aim for at least 500 independent images per class; do not train a release model with
  fewer than 200 verified training images per class plus independent validation/test sets.
- FoodLensVN lists CC BY-SA 4.0 at dataset level and 20 dishes, but its card says image
  sources are tracked per row and licensing is best-effort. It remains in license-audit
  status until row-level source rights can be verified. Do not silently import it into
  the public model.

Run the dataset source-policy audit first:

```bash
python ml/audit_dataset_sources.py \\
  --registry ml/dataset_sources.json \\
  --output ml/output/dataset_sources_audit.json
```

This report checks that registry flags are internally consistent. It is not a legal opinion or independent certification of rights. Only sources explicitly approved in the registry may be included in a public model build.

Run the dataset coverage and licensing gate:

```bash
python ml/audit_dataset.py \
  --dataset-zip Vietnamese_StreetFood_14Class.zip \
  --taxonomy ml/vietnamese_food_taxonomy.json \
  --output ml/output/data_audit.json
```

The audit is expected to report missing classes. That is intentional: it prevents a
14-class model from being mislabeled as a 50-class release. Model 0.2 training is
unblocked only when all 50 classes pass the provenance, volume and split checks.
