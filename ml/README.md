# Vietnamese Food AI training

This folder contains the reproducible first-stage training pipeline for Cal Scanner VN.

## Dataset
The initial training source is HoagMin/Vietnamese_StreetFood_Dataset on Hugging Face.
It contains about 3,500 images across 14 Vietnamese street-food classes and is marked
CC BY 4.0 by its publisher. Keep the dataset attribution and license with every model
release. Do not silently merge datasets with NonCommercial or ShareAlike restrictions.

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
