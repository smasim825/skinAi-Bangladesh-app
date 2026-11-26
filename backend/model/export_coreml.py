"""
Exports bd_skinnet_int8.pth -> bd_skinnet.mlmodel (Apple CoreML)
so iOS users can download the offline AI pack and run inference natively
without any third-party C++ runtime dependencies.
"""

from __future__ import annotations

import argparse
from pathlib import Path

import coremltools as ct
import torch
import torch.nn as nn

from model.bd_skinnet import BDSkinNet, IMAGE_SIZE, load_model


def _dequantize_module(module: nn.Module) -> nn.Module:
    """Replace DynamicQuantizedLinear layers with standard float32 nn.Linear."""
    for name, child in list(module.named_children()):
        if isinstance(child, torch.ao.nn.quantized.dynamic.Linear):
            weight = child.weight().dequantize()
            has_bias = child.bias() is not None
            linear = nn.Linear(child.in_features, child.out_features, bias=has_bias)
            with torch.no_grad():
                linear.weight.copy_(weight)
                if has_bias:
                    linear.bias.copy_(child.bias())
            setattr(module, name, linear)
        else:
            _dequantize_module(child)
    return module


def export_coreml(checkpoint_path: str, output_path: str | None = None) -> Path:
    ckpt_file = Path(checkpoint_path)
    out_file = (
        Path(output_path)
        if output_path
        else ckpt_file.parent / "bd_skinnet.mlmodel"
    )
    out_file.parent.mkdir(parents=True, exist_ok=True)

    model = load_model(str(ckpt_file), device="cpu")
    model = _dequantize_module(model)
    model.eval()

    dummy = torch.randn(1, 3, IMAGE_SIZE, IMAGE_SIZE)
    with torch.no_grad():
        traced = torch.jit.trace(model, dummy)

    mlmodel = ct.convert(
        traced,
        inputs=[ct.TensorType(name="pixel_values", shape=(1, 3, IMAGE_SIZE, IMAGE_SIZE))],
        outputs=[ct.TensorType(name="logits")],
        convert_to="neuralnetwork",
    )
    mlmodel.save(str(out_file))
    size_mb = out_file.stat().st_size / 1e6
    print(f"Exported CoreML model: {out_file} ({size_mb:.1f} MB)")
    return out_file


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--checkpoint", required=True, help="Path to .pth checkpoint")
    parser.add_argument("--output", default=None, help="Output .mlmodel path")
    args = parser.parse_args()
    export_coreml(args.checkpoint, args.output)
