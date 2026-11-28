"""
One-time script: exports bd_skinnet_best.pth -> bd_skinnet.onnx (+ labels JSON)
so mobile users can optionally download the offline AI pack inside the app.

Usage:
    python model/export_onnx.py --checkpoint model/checkpoints/bd_skinnet_best.pth
"""

import argparse
import json
from pathlib import Path

import torch

from model.bd_skinnet import IMAGE_SIZE, load_model
from model.disease_labels import CLASS_NAMES, NUM_CLASSES
from model.export_coreml import _dequantize_module


def export_onnx(checkpoint_path: str, output_path: str | None = None) -> None:
    ckpt_file = Path(checkpoint_path)
    if output_path is None:
        onnx_file = ckpt_file.parent / "bd_skinnet.onnx"
    else:
        onnx_file = Path(output_path)
    onnx_file.parent.mkdir(parents=True, exist_ok=True)

    print(f"Loading checkpoint: {ckpt_file}")
    ckpt = torch.load(ckpt_file, map_location="cpu", weights_only=False)

    class_to_idx = ckpt.get("class_to_idx")
    if isinstance(class_to_idx, dict) and len(class_to_idx) == NUM_CLASSES:
        ordered_labels = [
            name for name, _ in sorted(class_to_idx.items(), key=lambda kv: kv[1])
        ]
    else:
        ordered_labels = list(CLASS_NAMES)

    model = load_model(str(ckpt_file), device="cpu")
    model = _dequantize_module(model)
    model.eval()

    dummy = torch.randn(1, 3, IMAGE_SIZE, IMAGE_SIZE)
    export_kwargs = dict(
        export_params=True,
        opset_version=17,
        do_constant_folding=True,
        input_names=["pixel_values"],
        output_names=["logits"],
    )
    try:
        torch.onnx.export(model, dummy, str(onnx_file), dynamo=False, **export_kwargs)
    except TypeError:
        torch.onnx.export(model, dummy, str(onnx_file), **export_kwargs)

    labels_file = onnx_file.with_name("bd_skinnet_labels.json")
    labels_file.write_text(
        json.dumps({"labels": ordered_labels}, indent=2),
        encoding="utf-8",
    )

    size_mb = onnx_file.stat().st_size / 1e6
    print(f"Exported ONNX model: {onnx_file} ({size_mb:.1f} MB)")
    print(f"Saved labels: {labels_file}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--checkpoint",
        required=True,
        help="Path to bd_skinnet_best.pth",
    )
    parser.add_argument(
        "--output",
        default=None,
        help="Output .onnx path (default: same dir as checkpoint)",
    )
    args = parser.parse_args()
    export_onnx(args.checkpoint, args.output)
