"""
webhook/server.py — FastAPI backend for SkinAI Bangladesh mobile & web clients.

Endpoints:
  GET  /health
  POST /api/cases
  GET  /api/cases/{case_id}
  POST /api/chat
  GET  /api/offline-model/meta
  GET  /api/offline-model
"""

from __future__ import annotations

import logging
import os
import re
import time
from collections import defaultdict, deque

try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass

from fastapi import BackgroundTasks, FastAPI, File, Form, Request, Response, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse, JSONResponse

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(name)s | %(message)s",
)
logger = logging.getLogger("skinai_api")

app = FastAPI(title="SkinAI Bangladesh API")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)
_BOOT_TS = time.time()


@app.on_event("startup")
def _warm_model() -> None:
    """Start loading BD-SkinNet in the background so the first scan isn't slow."""
    if os.environ.get("SKINAI_NO_WARMUP"):
        return
    from model import service as model_service
    model_service.warm_up_async()


# --- Health ---

@app.get("/health")
def health() -> JSONResponse:
    return JSONResponse({
        "status": "ok",
        "uptime_sec": int(time.time() - _BOOT_TS),
        "groq_configured": bool(os.environ.get("GROQ_API_KEY")),
        "gemini_configured": bool(os.environ.get("GEMINI_API_KEY")),
        "model_loaded": _model_loaded(),
    })


def _model_loaded() -> bool:
    from model import service as model_service
    return model_service._model is not None


@app.get("/")
def root() -> JSONResponse:
    return JSONResponse({
        "service": "SkinAI Bangladesh API",
        "health": "/health",
        "endpoints": [
            "GET  /health",
            "POST /api/cases",
            "GET  /api/cases/{case_id}",
            "POST /api/chat",
            "POST /api/transcribe",
            "GET  /api/offline-model/meta",
            "GET  /api/offline-model",
        ],
    })


# --- Case API ---

MAX_IMAGE_BYTES = 2 * 1024 * 1024
_API_RATE_MAX = 20          # requests per window per client IP
_API_RATE_WINDOW_SEC = 60
_api_hits: dict[str, deque] = defaultdict(lambda: deque(maxlen=_API_RATE_MAX))

# /lite checklist ids → the Bengali words severity.engine.ESCALATION_KEYWORDS matches
RED_FLAG_KEYWORDS = {
    "fever":     "জ্বর",
    "spreading": "ছড়িয়ে",
    "pain":      "ব্যথা",
    "bleeding":  "রক্ত",
}


def _api_rate_ok(client_ip: str) -> bool:
    now = time.time()
    hits = _api_hits[client_ip]
    while hits and now - hits[0] > _API_RATE_WINDOW_SEC:
        hits.popleft()
    if len(hits) >= _API_RATE_MAX:
        return False
    hits.append(now)
    return True


def _client_ip(request: Request) -> str:
    fwd = request.headers.get("x-forwarded-for", "")
    return fwd.split(",")[0].strip() if fwd else (request.client.host if request.client else "?")


def _laplacian_variance(img_bytes: bytes) -> float:
    """Measure image sharpness via OpenCV Laplacian variance (<0 if unreadable)."""
    try:
        import cv2
        import numpy as np

        arr = np.frombuffer(img_bytes, dtype=np.uint8)
        gray = cv2.imdecode(arr, cv2.IMREAD_GRAYSCALE)
        if gray is None:
            return -1.0
        return float(cv2.Laplacian(gray, cv2.CV_64F).var())
    except Exception:
        return -1.0


@app.post("/api/cases")
async def create_case(
    request: Request,
    image: UploadFile = File(...),
    red_flags: list[str] = Form(default=[]),
    district: str = Form(default=""),
    consent: str = Form(default="false"),
    client_ts: str = Form(default=""),
) -> JSONResponse:
    """Triage one synced /lite case. Stores it for doctor review only with consent."""
    if not _api_rate_ok(_client_ip(request)):
        return JSONResponse({"error": "rate_limited"}, status_code=429)

    img_bytes = await image.read(MAX_IMAGE_BYTES + 1)
    if not img_bytes:
        return JSONResponse({"error": "empty_image"}, status_code=400)
    if len(img_bytes) > MAX_IMAGE_BYTES:
        return JSONResponse({"error": "image_too_large", "max_bytes": MAX_IMAGE_BYTES},
                            status_code=413)

    unknown = [f for f in red_flags if f not in RED_FLAG_KEYWORDS]
    if unknown:
        return JSONResponse({"error": "unknown_red_flag", "values": unknown}, status_code=400)

    blur = _laplacian_variance(img_bytes)
    if blur < 0:
        return JSONResponse({"error": "unreadable_image"}, status_code=400)
    if blur < 12.0:
        return JSONResponse({"error": "blurry_image", "blur": round(blur, 1)}, status_code=422)

    from model import service as model_service
    pred = model_service.run_inference(img_bytes)
    if not pred.get("available"):
        return JSONResponse({"error": "model_unavailable",
                             "message_en": model_service.UNAVAILABLE_EN,
                             "message_bn": model_service.UNAVAILABLE_BN}, status_code=503)

    from severity.engine import compute_tier, explain_tier
    from model.disease_labels import get_bengali
    transcript = " ".join(RED_FLAG_KEYWORDS[f] for f in red_flags)
    tier_result = compute_tier(pred["disease"], pred["confidence"], transcript)
    reasons = explain_tier(pred["disease"], pred["confidence"], transcript)

    case_id = None
    if consent.strip().lower() in ("true", "1", "yes", "on"):
        from cases.store import add_case
        case_id = add_case(
            consent=True, source="lite", image=img_bytes,
            ai_disease=pred["disease"], ai_conf=pred["confidence"],
            ai_tier=tier_result["tier"], reasons=reasons,
            red_flags=list(red_flags), district=district,
        )

    try:
        from analytics.db import log_event
        conf = pred["confidence"]
        log_event("triage_lite", disease_class=pred["disease"], tier=tier_result["tier"],
                  conf_bucket="high" if conf >= 0.60 else ("medium" if conf >= 0.40 else "low"))
    except Exception:
        pass

    return JSONResponse({
        "case_id": case_id,
        "disease": pred["disease"],
        "disease_bn": get_bengali(pred["disease"]),
        "confidence": round(pred["confidence"], 4),
        "tier": tier_result["tier"],
        "urgency_label": tier_result["urgency_label"],
        "action_en": tier_result["action"],
        "action_bn": tier_result["bengali_text"],
        "facility": tier_result["facility"],
        "reasons": reasons,
        "bytes_received": len(img_bytes),
    })


@app.get("/api/cases/{case_id}")
def get_case_status(case_id: str) -> JSONResponse:
    """Status + doctor decision for a synced case (no photo, no notes about others)."""
    from cases.store import get_case
    from severity.engine import TIER_ACTIONS
    case = get_case(case_id)
    if case is None:
        return JSONResponse({"error": "not_found"}, status_code=404)
    out = {"case_id": case_id, "status": case["status"], "ai_tier": case["ai_tier"]}
    if case["status"] != "pending":
        act = TIER_ACTIONS[int(case["dr_tier"])]
        out.update({
            "dr_disease": case["dr_disease"],
            "dr_tier": case["dr_tier"],
            "dr_note": case["dr_note"] or "",
            "dr_action_en": act["action"],
            "dr_action_bn": act["bengali_text"],
        })
    return JSONResponse(out)


def _resolve_offline_model_path(platform: str = "ios") -> tuple[str | None, str]:
    ext = "mlmodel" if platform == "ios" else "onnx"
    filename = f"bd_skinnet.{ext}"
    env_key = "SKINAI_COREML_PATH" if platform == "ios" else "SKINAI_ONNX_PATH"
    candidates = [
        os.environ.get(env_key, ""),
        os.path.join(os.path.dirname(os.path.dirname(__file__)), "model", "checkpoints", filename),
    ]
    for path in candidates:
        if path and os.path.isfile(path):
            return path, filename
    return None, filename


@app.get("/api/offline-model/meta")
def offline_model_meta(platform: str = "ios") -> JSONResponse:
    """Metadata for optional in-app offline AI model download."""
    from model.disease_labels import CLASS_NAMES

    model_path, filename = _resolve_offline_model_path(platform)
    if model_path is None:
        return JSONResponse({
            "available": False,
            "size_bytes": 0,
            "version": "1.0",
            "filename": filename,
            "labels": CLASS_NAMES,
        })
    return JSONResponse({
        "available": True,
        "size_bytes": os.path.getsize(model_path),
        "version": "1.0",
        "filename": filename,
        "labels": CLASS_NAMES,
    })


@app.get("/api/offline-model")
def download_offline_model(platform: str = "ios") -> Response:
    """Stream exported offline model for optional on-device mobile screening."""
    model_path, filename = _resolve_offline_model_path(platform)
    if model_path is None:
        return JSONResponse(
            {"error": "offline_model_not_ready"},
            status_code=404,
        )
    return FileResponse(
        model_path,
        media_type="application/octet-stream",
        filename=filename,
    )


def _grounded_chat_answer(question: str, lang: str) -> str:
    q = question.lower()
    is_bn = lang == "bn" or any("\u0980" <= ch <= "\u09ff" for ch in question)

    if any(k in q for k in ["ডাক্তার", "কখন", "doctor", "urgent", "emergency", "hospital", "জরুরি"]):
        return (
            "জ্বর, দ্রুত ছড়িয়ে পড়া দাগ, তীব্র ব্যথা, ফোলা বা রক্তপাত থাকলে আজই জেলা হাসপাতাল বা নিকটস্থ চিকিৎসকের কাছে যান। সাধারণ চর্মরোগ হলে ৪৮ ঘণ্টার মধ্যে উপজেলা স্বাস্থ্য কমপ্লেক্সে দেখাতে পারেন।"
            if is_bn
            else "Seek urgent care TODAY at a District Hospital if you have fever, rapid spreading, severe pain, pus, or bleeding. For routine skin conditions, visit an Upazila Health Complex within 48 hours."
        )

    if any(k in q for k in ["চিকিৎসা", "ওষুধ", "করণীয়", "treatment", "medicine", "cream", "cure"]):
        return (
            "সঠিক চিকিৎসা রোগের ধরনের ওপর নির্ভর করে। ছত্রাকজনিত দাদে অ্যান্টিফাঙ্গাল ক্রিম, খোস-পাঁচড়ায় পারমেথ্রিন লোশন এবং একজিমায় ময়েশ্চারাইজার ও চিকিৎসকের পরামর্শে ক্রিম ব্যবহৃত হয়। নিজে থেকে স্টেরয়েড ক্রিম ব্যবহার করবেন না।"
            if is_bn
            else "Treatment depends on the condition: fungal infections (Tinea) need antifungal creams, Scabies requires prescribed permethrin lotion for the household, and Eczema responds to gentle moisturizers and doctor-prescribed topical care. Avoid over-the-counter steroid creams without medical advice."
        )

    if any(k in q for k in ["scabies", "খোস", "পাঁচড়া"]):
        return (
            "খোস-পাঁচড়া (Scabies) একটি ছোঁয়াচে পরজীবীজনিত চর্মরোগ, যা রাতে বেশি চুলকায়। চিকিৎসকের পরামর্শে পরিবারের সবাইকে একসাথে চিকিৎসা নিতে হয় এবং কাপড় ও বিছানা গরম পানিতে ধুতে হয়।"
            if is_bn
            else "Scabies is a contagious mite infestation causing intense itching, especially at night. All close household contacts usually need simultaneous treatment, and bedding/clothes should be washed in hot water."
        )

    if any(k in q for k in ["tinea", "ringworm", "দাদ", "টিনিয়া", "fungal"]):
        return (
            "দাদ (Tinea) একটি ছত্রাকজনিত সংক্রমণ, যাতে গোল বা রিং-আকৃতির চুলকানিযুক্ত দাগ হয়। জায়গাটি শুষ্ক ও পরিষ্কার রাখুন এবং ফার্মাসিস্ট বা চিকিৎসকের পরামর্শে অ্যান্টিফাঙ্গাল ক্রিম ব্যবহার করুন।"
            if is_bn
            else "Tinea (Ringworm) is a common fungal infection forming ring-shaped, scaly, itchy patches. Keep the area clean and dry, avoid sharing towels, and use an antifungal cream recommended by a pharmacist or doctor."
        )

    if any(k in q for k in ["eczema", "একজিমা", "atopic", "অ্যাটোপিক", "contact", "কন্টাক্ট"]):
        return (
            "একজিমা ও ডার্মাটাইটিস ছোঁয়াচে নয়। ত্বক শুষ্ক হলে সুগন্ধিমুক্ত ময়েশ্চারাইজার ব্যবহার করুন, কড়া সাবান এড়িয়ে চলুন এবং তীব্র লালচে বা রস গড়ালে চিকিৎসকের পরামর্শ নিন।"
            if is_bn
            else "Eczema and dermatitis are not contagious. Use fragrance-free moisturizers regularly, avoid harsh soaps or known irritants, and consult a doctor if the skin cracks, oozes, or becomes painful."
        )

    if any(k in q for k in ["vitiligo", "শ্বেতী", "সাদা"]):
        return (
            "শ্বেতী রোগ (Vitiligo) ছোঁয়াচে নয় এবং শরীরের রোগ প্রতিরোধ ক্ষমতার পরিবর্তনের কারণে ত্বকের রঙ হালকা হয়ে যায়। রোদ থেকে ত্বক সুরক্ষিত রাখুন এবং চর্মরোগ বিশেষজ্ঞের পরামর্শ নিন।"
            if is_bn
            else "Vitiligo is not contagious; it causes loss of skin pigment due to autoimmune changes. Protect affected skin from sunburn and consult a dermatologist for targeted topical or light therapy."
        )

    if any(k in q for k in ["seborrheic", "সেবোরিক", "খুশকি"]):
        return (
            "সেবোরিক ডার্মাটাইটিস সাধারণত মাথার ত্বক বা মুখের তৈলাক্ত অংশে খুশকি ও লালচে ভাব তৈরি করে। মেডিকেটেড অ্যান্টি-ড্যানড্রাফ শ্যাম্পু ও মৃদু ক্লিনজার ব্যবহারে এটি নিয়ন্ত্রণে থাকে।"
            if is_bn
            else "Seborrheic Dermatitis causes flaky, scaly patches on oily areas like the scalp, eyebrows, or sides of the nose. Medicated anti-dandruff shampoos and gentle cleansers help control flare-ups."
        )

    return (
        "SkinAI একজিমা, দাদ (টিনিয়া), খোস-পাঁচড়া, অ্যাটোপিক ডার্মাটাইটিস, কন্টাক্ট ডার্মাটাইটিস, সেবোরিক ডার্মাটাইটিস এবং শ্বেতী রোগ সম্পর্কে প্রাথমিক তথ্য দেয়। নির্দিষ্ট কোনো রোগ সম্পর্কে জানতে নাম লিখুন অথবা ছবি স্ক্যান করুন।"
        if is_bn
        else "SkinAI provides preliminary information on Eczema, Tinea (Ringworm), Scabies, Atopic Dermatitis, Contact Dermatitis, Seborrheic Dermatitis, and Vitiligo. Ask about any of these conditions, symptoms, or when to see a doctor."
    )


async def _ask_groq(question: str, lang: str) -> str | None:
    api_key = os.environ.get("GROQ_API_KEY", "").strip()
    if not api_key:
        return None

    import httpx

    is_bn = lang == "bn" or any("\u0980" <= ch <= "\u09ff" for ch in question)
    reply_lang = "Bengali (বাংলা)" if is_bn else "English"
    system_prompt = (
        "You are SkinAI Bangladesh's helpful medical triage assistant. "
        "Note: In Bengali, 'দাদ' means Tinea/Ringworm (fungal infection, NOT grandfather), "
        "'খোস-পাঁচড়া' means Scabies, 'একজিমা' means Eczema, 'শ্বেতী' means Vitiligo, "
        "and 'সেবোরিক' means Seborrheic Dermatitis. "
        "Answer clearly, empathetically, and concisely (3-5 sentences) in "
        f"{reply_lang}. Focus on preliminary skin health guidance for Bangladesh "
        "(common conditions: Eczema, Tinea/Ringworm, Scabies, Atopic Dermatitis, "
        "Contact Dermatitis, Seborrheic Dermatitis, Vitiligo), safe hygiene/care tips, "
        "and when to seek care (Local Pharmacy for mild/non-urgent, Upazila Health "
        "Complex within 48h for routine, District Hospital TODAY if fever, rapid "
        "spreading, severe pain, pus, or bleeding). Never diagnose definitively or "
        "prescribe controlled/steroid medications; remind the user to consult a doctor "
        "for confirmation."
    )

    payload = {
        "model": os.environ.get("GROQ_MODEL", "openai/gpt-oss-120b"),
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": question},
        ],
        "temperature": 0.3,
        "max_tokens": 1000,
    }

    async with httpx.AsyncClient(timeout=20.0) as client:
        resp = await client.post(
            "https://api.groq.com/openai/v1/chat/completions",
            headers={
                "Authorization": f"Bearer {api_key}",
                "Content-Type": "application/json",
            },
            json=payload,
        )
        resp.raise_for_status()
        data = resp.json()
        choices = data.get("choices") or []
        if choices:
            content = (choices[0].get("message") or {}).get("content", "")
            return content.strip() or None
    return None


@app.post("/api/chat")
async def chat_endpoint(request: Request) -> JSONResponse:
    """Bilingual grounded skin health Q&A endpoint."""
    try:
        payload = await request.json()
    except Exception:
        return JSONResponse({"error": "invalid_json"}, status_code=400)

    question = str(payload.get("question", "")).strip()
    lang = str(payload.get("lang", "en")).strip().lower()
    if not question:
        return JSONResponse({"error": "empty_question"}, status_code=400)

    if os.environ.get("GROQ_API_KEY") or os.environ.get("GEMINI_API_KEY"):
        try:
            import asyncio
            from rag.retriever import answer_question
            ans = await asyncio.to_thread(answer_question, question, lang=lang)
            if ans and ans.strip():
                return JSONResponse({"answer": ans.strip(), "source": "rag"})
        except Exception as exc:
            logger.warning("RAG chat fallback triggered: %s", exc)

    if os.environ.get("GROQ_API_KEY"):
        try:
            ans = await _ask_groq(question, lang)
            if ans:
                return JSONResponse({"answer": ans, "source": "groq"})
        except Exception as exc:
            logger.warning("Groq chat fallback triggered: %s", exc)

    return JSONResponse({
        "answer": _grounded_chat_answer(question, lang),
        "source": "grounded_kb",
    })


@app.post("/api/transcribe")
async def transcribe_endpoint(
    audio: UploadFile = File(...),
    language: str = Form(default="bn"),
) -> JSONResponse:
    """Transcribe Bengali or English voice audio using Groq Whisper."""
    api_key = os.environ.get("GROQ_API_KEY", "").strip()
    if not api_key:
        return JSONResponse({"error": "groq_not_configured"}, status_code=503)

    audio_bytes = await audio.read(10 * 1024 * 1024 + 1)
    if not audio_bytes:
        return JSONResponse({"error": "empty_audio"}, status_code=400)
    if len(audio_bytes) > 10 * 1024 * 1024:
        return JSONResponse({"error": "audio_too_large"}, status_code=413)

    lang_short = "bn" if language.lower().startswith("bn") else "en"
    fname = audio.filename or "voice.m4a"
    ctype = audio.content_type or ""
    if not ctype or ctype == "application/octet-stream":
        ext = os.path.splitext(fname)[1].lower()
        ctype = {
            ".m4a": "audio/mp4",
            ".mp4": "audio/mp4",
            ".wav": "audio/wav",
            ".mp3": "audio/mpeg",
            ".webm": "audio/webm",
            ".ogg": "audio/ogg",
        }.get(ext, "audio/mp4")

    import httpx

    try:
        async with httpx.AsyncClient(timeout=30.0) as client:
            resp = await client.post(
                "https://api.groq.com/openai/v1/audio/transcriptions",
                headers={"Authorization": f"Bearer {api_key}"},
                data={
                    "model": "whisper-large-v3",
                    "language": lang_short,
                    "response_format": "json",
                },
                files={
                    "file": (
                        fname,
                        audio_bytes,
                        ctype,
                    )
                },
            )
            if resp.status_code >= 400:
                logger.warning(
                    "Groq transcription failed (%s): %s",
                    resp.status_code,
                    resp.text[:300],
                )
                return JSONResponse(
                    {"error": "transcription_failed", "detail": resp.text[:200]},
                    status_code=422 if resp.status_code == 400 else 502,
                )
            text = (resp.json().get("text") or "").strip()
            return JSONResponse({"text": text, "language": lang_short})
    except Exception as exc:
        logger.warning("Groq transcription failed: %s", exc)
        return JSONResponse({"error": "transcription_failed"}, status_code=502)


# ---------------------------------------------------------------------------
# Banglalink Appzone / Applink SMS & Subscription Webhooks
# ---------------------------------------------------------------------------

_SMS_SEEN_IDS: dict[str, float] = {}


def _is_duplicate_sms(request_id: str) -> bool:
    if not request_id:
        return False
    now = time.time()
    for k in [k for k, exp in _SMS_SEEN_IDS.items() if exp <= now]:
        del _SMS_SEEN_IDS[k]
    if request_id in _SMS_SEEN_IDS:
        return True
    _SMS_SEEN_IDS[request_id] = now + 600.0
    return False


def _normalize_tel_address(raw: str) -> str:
    addr = (raw or "").strip()
    if addr.lower().startswith("tel:"):
        return "tel:" + "".join(ch for ch in addr[4:] if ch.isalnum() or ch in "+_-").lstrip("+")
    digits = "".join(ch for ch in addr if ch.isdigit())
    if digits.startswith("00"):
        digits = digits[2:]
    if digits.startswith("0") and len(digits) == 11:
        digits = "88" + digits
    return f"tel:{digits}" if digits else addr


# 7 English (+ Banglish) & 7 Bangla condition keywords checked on the server
# for Banglalink AppLink MO SMS routing (`21213`).
SMS_CONDITION_KEYWORDS: list[dict] = [
    {
        "condition": "Tinea",
        "en_keys": ("tinea", "ringworm", "fungal", "daaad", "daad", "dad"),
        "bn_keys": ("দাদ", "টিনিয়া"),
        "reply_en": (
            "SkinAI (Tinea/Ringworm): Fungal infection causing itchy ring-shaped patches. "
            "Keep skin clean & dry, avoid sharing towels, and ask a pharmacist/doctor for "
            "antifungal cream. Avoid steroid creams."
        ),
        "reply_bn": (
            "SkinAI (দাদ/টিনিয়া): এটি ছত্রাকজনিত সংক্রমণ। জায়গাটি শুষ্ক ও পরিষ্কার রাখুন, "
            "তোয়ালে শেয়ার করবেন না এবং চিকিৎসক/ফার্মাসিস্টের পরামর্শে অ্যান্টিফাঙ্গাল ক্রিম দিন। "
            "স্টেরয়েড ক্রিম এড়িয়ে চলুন।"
        ),
    },
    {
        "condition": "Eczema",
        "en_keys": ("eczema", "ekjima", "exima"),
        "bn_keys": ("একজিমা",),
        "reply_en": (
            "SkinAI (Eczema): Non-contagious dry, itchy skin inflammation. "
            "Use fragrance-free moisturizer after bathing, avoid harsh soaps, and "
            "visit an Upazila Health Complex or doctor if skin cracks or oozes."
        ),
        "reply_bn": (
            "SkinAI (একজিমা): এটি ছোঁয়াচে নয়। গোসলের পর সুগন্ধিমুক্ত ময়েশ্চারাইজার লাগান, "
            "কড়া সাবান এড়িয়ে চলুন এবং ত্বক ফেটে রস গড়ালে চিকিৎসকের পরামর্শ নিন।"
        ),
    },
    {
        "condition": "Scabies",
        "en_keys": ("scabies", "khos", "khospachra", "pachra"),
        "bn_keys": ("খোস", "পাঁচড়া", "খোস-পাঁচড়া"),
        "reply_en": (
            "SkinAI (Scabies): Contagious mite rash causing intense night itching. "
            "See a doctor for permethrin lotion for all household contacts and wash "
            "bedding/clothes in hot water."
        ),
        "reply_bn": (
            "SkinAI (খোস-পাঁচড়া): এটি ছোঁয়াচে ও রাতে বেশি চুলকায়। চিকিৎসকের পরামর্শে "
            "পরিবারের সবাইকে একসাথে পারমেথ্রিন লোশন ব্যবহার করতে হবে এবং কাপড় গরম পানিতে ধুতে হবে।"
        ),
    },
    {
        "condition": "Vitiligo",
        "en_keys": ("vitiligo", "sweti", "sheti", "shweti"),
        "bn_keys": ("শ্বেতী", "সাদা দাগ"),
        "reply_en": (
            "SkinAI (Vitiligo): Non-contagious pigment loss. Protect skin from strong sun "
            "with SPF/clothing and consult a dermatologist for targeted topical or light care."
        ),
        "reply_bn": (
            "SkinAI (শ্বেতী): এটি ছোঁয়াচে নয়। রোদ থেকে ত্বক সুরক্ষিত রাখুন এবং "
            "চর্মরোগ বিশেষজ্ঞের পরামর্শে চিকিৎসা নিন।"
        ),
    },
    {
        "condition": "Atopic Dermatitis",
        "en_keys": ("atopic", "atopic dermatitis"),
        "bn_keys": ("অ্যাটোপিক", "এটোপিক"),
        "reply_en": (
            "SkinAI (Atopic Dermatitis): Chronic allergic/dry skin flare-ups. "
            "Apply thick moisturizer within 5 mins of bathing, wear loose cotton, and "
            "consult a doctor for severe flares."
        ),
        "reply_bn": (
            "SkinAI (অ্যাটোপিক ডার্মাটাইটিস): এটি অ্যালার্জি ও শুষ্ক ত্বকের সমস্যা। "
            "গোসলের পরপরই ময়েশ্চারাইজার লাগান, সুতি কাপড় পরুন এবং তীব্র হলে ডাক্তার দেখান।"
        ),
    },
    {
        "condition": "Contact Dermatitis",
        "en_keys": ("contact", "contact dermatitis"),
        "bn_keys": ("কন্টাক্ট",),
        "reply_en": (
            "SkinAI (Contact Dermatitis): Rash triggered by soap, detergent, metal, or plants. "
            "Wash gently with mild water, avoid the trigger, and see a doctor if blisters or "
            "swelling appear."
        ),
        "reply_bn": (
            "SkinAI (কন্টাক্ট ডার্মাটাইটিস): সাবান, ডিটারজেন্ট বা অ্যালার্জির সংস্পর্শে হয়। "
            "কারণটি এড়িয়ে চলুন, মৃদু পানি দিয়ে ধুয়ে নিন এবং ফোস্কা পড়লে ডাক্তার দেখান।"
        ),
    },
    {
        "condition": "Seborrheic Dermatitis",
        "en_keys": ("seborrheic", "seborik", "dandruff", "khushki"),
        "bn_keys": ("সেবোরিক", "খুশকি"),
        "reply_en": (
            "SkinAI (Seborrheic Dermatitis): Flaky, scaly patches on scalp or oily face areas. "
            "Use a medicated anti-dandruff shampoo and gentle cleanser; see a doctor if persistent."
        ),
        "reply_bn": (
            "SkinAI (সেবোরিক ডার্মাটাইটিস): মাথার ত্বক বা মুখের তৈলাক্ত অংশে খুশকি ও লালচে দাগ হয়। "
            "মেডিকেটেড অ্যান্টি-ড্যানড্রাফ শ্যাম্পু ও মৃদু ক্লিনজার ব্যবহার করুন।"
        ),
    },
]


def _match_sms_keyword(query: str) -> dict | None:
    """Match any of the 7 English (+ Banglish) or 7 Bangla disease keywords."""
    q_norm = " ".join(query.lower().split())
    if not q_norm:
        return None
    for entry in SMS_CONDITION_KEYWORDS:
        if any(k in q_norm for k in entry["bn_keys"]) or any(
            re.search(rf"\b{re.escape(k)}\b", q_norm) for k in entry["en_keys"]
        ):
            return entry
    return None


async def _unregister_applink_subscriber(subscriber: str) -> dict:
    """Honour MO opt-out (STOP/UNSUB/OFF) via AppLink Subscription Unregister API."""
    app_id = os.environ.get("APPLINK_APP_ID", "").strip()
    password = os.environ.get("APPLINK_PASSWORD", "").strip()
    sub_url = os.environ.get(
        "APPLINK_SUBSCRIPTION_URL", "https://api.applink.com.bd/subscription/send"
    ).strip()
    if not app_id or not password:
        return {"unregistered": False, "reason": "applink_credentials_not_configured"}

    import httpx

    payload = {
        "version": "1.0",
        "applicationId": app_id,
        "password": password,
        "subscriberId": _normalize_tel_address(subscriber),
        "action": "0",
    }
    try:
        async with httpx.AsyncClient(timeout=15.0) as client:
            resp = await client.post(
                sub_url,
                headers={"Content-Type": "application/json;charset=utf-8"},
                json=payload,
            )
            data = resp.json() if resp.content else {}
            return {
                "unregistered": resp.status_code < 400 and str(data.get("statusCode", "")) == "S1000",
                "statusCode": str(data.get("statusCode", "")),
            }
    except Exception as exc:
        logger.warning("Applink unregister failed: %s", exc)
        return {"unregistered": False, "reason": str(exc)}


async def _send_applink_sms(destination: str, message: str) -> dict:
    app_id = os.environ.get("APPLINK_APP_ID", "").strip()
    password = os.environ.get("APPLINK_PASSWORD", "").strip()
    sender = os.environ.get("APPLINK_SENDER", "").strip()
    sms_url = os.environ.get("APPLINK_SMS_URL", "https://api.applink.com.bd/sms/send").strip()
    if not app_id or not password:
        return {"sent": False, "reason": "applink_credentials_not_configured"}

    import httpx

    payload: dict = {
        "version": "1.0",
        "applicationId": app_id,
        "password": password,
        "message": message[:480],
        "destinationAddresses": [_normalize_tel_address(destination)],
        "deliveryStatusRequest": "0",
        "encoding": "0",
    }
    if sender:
        payload["sourceAddress"] = sender

    try:
        async with httpx.AsyncClient(timeout=15.0) as client:
            resp = await client.post(
                sms_url,
                headers={"Content-Type": "application/json;charset=utf-8"},
                json=payload,
            )
            data = resp.json() if resp.content else {}
            status_code = str(data.get("statusCode", ""))
            dest_resps = data.get("destinationResponses") or []
            dest_ok = all(str(r.get("statusCode", "")) == "S1000" for r in dest_resps) if dest_resps else True
            ok = resp.status_code < 400 and status_code == "S1000" and dest_ok
            return {
                "sent": ok,
                "httpStatus": resp.status_code,
                "statusCode": status_code,
                "statusDetail": str(data.get("statusDetail", "")),
            }
    except Exception as exc:
        logger.warning("Applink SMS send failed: %s", exc)
        return {"sent": False, "reason": str(exc)}


async def _process_sms_job(source: str, raw_msg: str) -> None:
    cleaned = " ".join(raw_msg.split()).strip()
    if not cleaned:
        return

    # 1. Recognise standard AppLink opt-out words first (02-sms.md compliance)
    if re.match(r"^(?:skinai\s+|skin\s+)?(stop|unsub|off)\b", cleaned, re.I):
        unsub = await _unregister_applink_subscriber(source)
        logger.info("SMS opt-out handled for %s (ok=%s)", source, unsub.get("unregistered"))
        return

    # 2. Strip optional subscription keyword (`skinai` / `skin`)
    parts = cleaned.split(None, 1)
    if parts and parts[0].lower() in {"skinai", "skin"}:
        question = parts[1].strip() if len(parts) > 1 else ""
    else:
        question = cleaned

    is_bn = any("\u0980" <= ch <= "\u09ff" for ch in question)
    lang = "bn" if is_bn else "en"
    matched_kw = _match_sms_keyword(question)

    if not question or question.lower() in {"help", "menu", "info", "হেল্প"}:
        reply = (
            "SkinAI: রোগের নাম লিখুন — দাদ, একজিমা, খোস-পাঁচড়া, শ্বেতী, অ্যাটোপিক, কন্টাক্ট, সেবোরিক। জরুরি হলে জেলা হাসপাতালে যান।"
            if is_bn or not raw_msg
            else "SkinAI Keywords: tinea/daad, eczema, scabies, vitiligo, atopic, contact, seborrheic. Reply with a keyword or question."
        )
    elif matched_kw and len(question.split()) <= 3:
        # Direct 7 EN / 7 BN keyword lookup (fast & deterministic for SMS keywords)
        reply = matched_kw["reply_bn"] if is_bn else matched_kw["reply_en"]
    else:
        reply = ""
        try:
            import asyncio
            from rag.retriever import answer_question
            reply = await asyncio.to_thread(answer_question, question, lang=lang)
        except Exception as exc:
            logger.warning("SMS RAG fallback: %s", exc)
        if not reply:
            if matched_kw:
                reply = matched_kw["reply_bn"] if is_bn else matched_kw["reply_en"]
            else:
                reply = _grounded_chat_answer(question, lang)

    reply = " ".join(reply.split())[:450]
    delivery = await _send_applink_sms(source, reply)
    logger.info("SMS reply processed for %s (sent=%s, code=%s)", source, delivery.get("sent"), delivery.get("statusCode"))


@app.api_route("/api/sms", methods=["GET", "POST", "HEAD"])
async def applink_sms_webhook(request: Request, background: BackgroundTasks) -> JSONResponse:
    """Banglalink Applink MO SMS receiver: acks S1000 immediately, processes in background."""
    ack = {"statusCode": "S1000", "statusDetail": "Success"}
    if request.method in ("GET", "HEAD"):
        return JSONResponse(ack)
    try:
        payload = await request.json()
    except Exception:
        return JSONResponse(ack)

    if not isinstance(payload, dict):
        return JSONResponse(ack)

    app_id = os.environ.get("APPLINK_APP_ID", "").strip()
    incoming_app_id = str(payload.get("applicationId", "")).strip()
    if app_id and incoming_app_id and incoming_app_id != app_id:
        return JSONResponse(ack)

    request_id = str(payload.get("requestId", "")).strip()
    if _is_duplicate_sms(request_id):
        return JSONResponse(ack)

    source = str(payload.get("sourceAddress", "")).strip()
    raw_msg = str(payload.get("message", "")).strip()
    if source and raw_msg:
        background.add_task(_process_sms_job, source, raw_msg)

    return JSONResponse(ack)


@app.post("/api/sms/send")
async def applink_sms_send_endpoint(request: Request) -> JSONResponse:
    """Send an outbound SMS triage/doctor alert via Banglalink Applink."""
    try:
        payload = await request.json()
    except Exception:
        return JSONResponse({"error": "invalid_json"}, status_code=400)

    destination = str(payload.get("destination", "")).strip()
    message = str(payload.get("message", "")).strip()
    if not destination or not message:
        return JSONResponse({"error": "destination_and_message_required"}, status_code=400)

    result = await _send_applink_sms(destination, message)
    status = 200 if result.get("sent") else 503
    return JSONResponse(result, status_code=status)


@app.api_route("/api/subscription", methods=["GET", "POST", "HEAD"])
async def applink_subscription_webhook(request: Request) -> JSONResponse:
    """Banglalink Applink subscription notification webhook (never logs password)."""
    ack = {"statusCode": "S1000", "statusDetail": "Success"}
    if request.method in ("GET", "HEAD"):
        return JSONResponse(ack)
    try:
        payload = await request.json()
    except Exception:
        payload = {}
    if isinstance(payload, dict):
        logger.info(
            "Subscription event: status=%s frequency=%s",
            payload.get("status"),
            payload.get("frequency"),
        )
    return JSONResponse(ack)


_DLR_STATUS_MAP = {
    "DELIVRD": "DELIVERED",
    "UNDELIV": "UNDELIVERABLE",
    "ACCEPTD": "ACCEPTED",
    "REJECTD": "REJECTED",
}


@app.api_route("/api/sms/dlr", methods=["GET", "POST", "HEAD"])
async def applink_sms_dlr_webhook(request: Request) -> JSONResponse:
    """Banglalink Applink SMS Delivery Status Report callback (02-sms.md)."""
    ack = {"statusCode": "S1000", "statusDetail": "Success"}
    if request.method in ("GET", "HEAD"):
        return JSONResponse(ack)
    try:
        payload = await request.json()
    except Exception:
        payload = {}
    if isinstance(payload, dict):
        raw_status = str(payload.get("deliveryStatus", "")).strip().upper()
        norm_status = _DLR_STATUS_MAP.get(raw_status, raw_status)
        logger.info(
            "SMS DLR: requestId=%s status=%s",
            payload.get("requestId"),
            norm_status,
        )
    return JSONResponse(ack)
