"""Modal serverless deployment for SkinAI Bangladesh FastAPI backend."""

from pathlib import Path
import modal

BACKEND_DIR = Path(__file__).resolve().parent.parent

app = modal.App("skinai-bd")

image = (
    modal.Image.debian_slim(python_version="3.11")
    .apt_install("libgl1", "libglib2.0-0", "libgomp1")
    .pip_install(
        "torch==2.10.0",
        "torchvision",
        extra_index_url="https://download.pytorch.org/whl/cpu",
    )
    .pip_install(
        "fastapi==0.118.0",
        "uvicorn[standard]==0.34.0",
        "python-multipart==0.0.20",
        "httpx==0.28.1",
        "requests==2.32.5",
        "python-dotenv==1.2.1",
        "huggingface_hub>=0.24.0",
        "timm==1.0.27",
        "albumentations==2.0.8",
        "Pillow==11.3.0",
        "opencv-python-headless==4.13.0.92",
        "numpy==2.2.6",
        "fpdf2>=2.7.6",
        "uharfbuzz>=0.30.0",
        "coremltools>=8.0",
        "onnx>=1.16.0",
    )
    .add_local_dir(
        str(BACKEND_DIR),
        remote_path="/app",
        copy=True,
        ignore=[
            "**/__pycache__",
            "**/*.pyc",
            ".pytest_cache",
            ".git",
            ".env",
            "*.db",
            "tests",
            "results",
            "docs",
        ],
    )
    .run_commands(
        "cd /app && python -c \"from huggingface_hub import hf_hub_download; from model.export_coreml import export_coreml; from model.export_onnx import export_onnx; ckpt = hf_hub_download(repo_id='rafilovestosuffer/bd-skinnet', filename='bd_skinnet_int8.pth'); export_coreml(ckpt, '/app/model/checkpoints/bd_skinnet.mlmodel'); export_onnx(ckpt, '/app/model/checkpoints/bd_skinnet.onnx')\"",
    )
)


@app.function(
    image=image,
    memory=4096,
    scaledown_window=300,
    secrets=[
        modal.Secret.from_name("skinai-secrets"),
        modal.Secret.from_name("applink-secrets"),
    ],
)
@modal.asgi_app()
def fastapi_app():
    import os
    import sys

    if "/app" not in sys.path:
        sys.path.insert(0, "/app")
    os.chdir("/app")

    from webhook.server import app as web_app

    return web_app
