# Backend Integration Documentation — SkinAI Bangladesh

This document records the audit of the existing SkinAI Bangladesh backend and specifies the exact API contracts used by the Flutter mobile application.

- **Existing Web/Backend Repository:** https://github.com/rafilovestosuffer/SkinAI-Bangladesh
- **Live Cloud Deployment:** https://rafilovestosuffer-skinai-bd.hf.space
- **Architecture:** Docker container on Hugging Face Spaces running `nginx` on port `7860` (public HTTPS), proxying `/health`, `/api/*`, `/webhook/*`, and `/debug/*` to a `FastAPI` (`uvicorn`) service on `127.0.0.1:8000`, and `/` to `Streamlit` on `127.0.0.1:8501`.

---

## 1. Existing ML Model (Server-Side Only)

- **Model:** `BD-SkinNet` (Swin Transformer Base + CBAM attention on all 4 stages, INT8 quantized PyTorch checkpoint `bd_skinnet_int8.pth` hosted on Hugging Face Hub `rafilovestosuffer/bd-skinnet`).
- **Input:** RGB image resized to `224×224`, normalized with ImageNet mean/std.
- **Supported Classes (8 total: 7 skin conditions + Normal):**
  1. `Atopic_Dermatitis` (অ্যাটোপিক ডার্মাটাইটিস) — Base Tier 2
  2. `Contact_Dermatitis` (কন্টাক্ট ডার্মাটাইটিস) — Base Tier 1
  3. `Eczema` (একজিমা) — Base Tier 2
  4. `Normal` (স্বাভাবিক ত্বক) — Base Tier 0 (or Tier 1 if confidence < 0.60)
  5. `Scabies` (খোস-পাঁচড়া) — Base Tier 2
  6. `Seborrheic_Dermatitis` (সেবোরিক ডার্মাটাইটিস) — Base Tier 1
  7. `Tinea` (দাদ (টিনিয়া)) — Base Tier 1
  8. `Vitiligo` (শ্বেতী রোগ) — Base Tier 2
- **Triage / Severity Tiers (`severity/engine.py`):**
  - `0` (`HEALTHY`): No treatment needed.
  - `1` (`NON-URGENT`): Consult local pharmacist within 3–5 days.
  - `2` (`ROUTINE`): Visit Upazila Health Complex within 48 hours.
  - `3` (`URGENT`): Seek emergency care TODAY at District Hospital (triggered by confidence < 0.40 or escalation keywords/red flags).

**Mobile Requirement:** The Flutter app never bundles or downloads model weights. All inference runs on the cloud server.

---

## 2. Existing REST API Endpoints

### 2.1 Health & Model Readiness Check
- **Endpoint:** `GET /health`
- **Authentication:** None
- **Headers:** `Accept: application/json`
- **Response (`200 OK`):**
  ```json
  {
    "status": "ok",
    "uptime_sec": 199139,
    "active_sessions": 0,
    "meta_configured": false,
    "telegram_configured": true,
    "gemini_configured": true,
    "model_loaded": true
  }
  ```

### 2.2 Submit Skin Screening Case (Inference + Triage)
- **Endpoint:** `POST /api/cases`
- **Authentication:** None (IP-based rate limit: **20 requests per 60 seconds** per client IP)
- **Content-Type:** `multipart/form-data`
- **Nginx Body Limit:** `3 MB` on `/api/`, FastAPI enforces `MAX_IMAGE_BYTES = 2 * 1024 * 1024` (2 MB).
- **Form Fields:**
  | Field | Type | Required | Description |
  |---|---|---|---|
  | `image` | File (JPEG/PNG) | Yes | Skin lesion photo (<= 2 MB). Server runs Laplacian blur check (`blur >= 50.0`). |
  | `red_flags` | `list[str]` (repeated field) | No | Allowed values only: `fever`, `spreading`, `pain`, `bleeding`. |
  | `district` | `str` | No | Bangladesh district name (e.g., `"Dhaka"`). |
  | `consent` | `str` | No | `"true"` / `"1"` / `"yes"` / `"on"` to store a 256px EXIF-stripped thumbnail for 7-day doctor review; `"false"` (default) runs inference without storing the case. |
  | `client_ts` | `str` | No | Optional client ISO-8601 timestamp. |

- **Success Response (`200 OK`):**
  ```json
  {
    "case_id": null,
    "disease": "Eczema",
    "disease_bn": "একজিমা",
    "confidence": 0.9584,
    "tier": 2,
    "urgency_label": "ROUTINE",
    "action_en": "Visit Upazila Health Complex within 48 hours",
    "action_bn": "৪৮ ঘণ্টার মধ্যে উপজেলা স্বাস্থ্য কমপ্লেক্সে যান",
    "facility": "Upazila Health Complex",
    "reasons": [
      {
        "signal": "class",
        "en": "Eczema usually needs routine care (tier 2).",
        "bn": "Eczema সাধারণত নিয়মিত স্তরের চিকিৎসা চায় (স্তর 2)।"
      }
    ],
    "bytes_received": 38120
  }
  ```
  *(When `consent=true`, `case_id` is a short UUID string instead of `null`.)*

- **Error Responses:**
  | HTTP Status | `error` field | Meaning |
  |---|---|---|
  | `400` | `empty_image` | Uploaded file is 0 bytes |
  | `400` | `unreadable_image` | Image cannot be decoded |
  | `400` | `unknown_red_flag` | Invalid value in `red_flags` |
  | `413` | `image_too_large` | Exceeds `2,097,152` bytes (2 MB) |
  | `422` | `blurry_image` | Laplacian variance < 50.0 (includes `"blur"` score) |
  | `429` | `rate_limited` | Exceeded 20 requests/minute |
  | `503` | `model_unavailable` | BD-SkinNet not loaded (includes `message_en`, `message_bn`) |

### 2.3 Check Doctor Review Status
- **Endpoint:** `GET /api/cases/{case_id}`
- **Authentication:** None
- **Response (`200 OK` — Pending):**
  ```json
  {
    "case_id": "abc123",
    "status": "pending",
    "ai_tier": 2
  }
  ```
- **Response (`200 OK` — Reviewed: `confirmed` or `overridden`):**
  ```json
  {
    "case_id": "abc123",
    "status": "confirmed",
    "ai_tier": 2,
    "dr_disease": "Eczema",
    "dr_tier": 2,
    "dr_note": "Apply mild emollient...",
    "dr_action_en": "Visit Upazila Health Complex within 48 hours",
    "dr_action_bn": "৪৮ ঘণ্টার মধ্যে উপজেলা স্বাস্থ্য কমপ্লেক্সে যান"
  }
  ```
- **Error Response (`404 Not Found`):** `{"error": "not_found"}` (also returned after the 7-day retention purge).

---

## 3. Feature Audit: Functional vs. Missing Backend Endpoints

| Feature | Status in Backend | Flutter App Behavior |
|---|---|---|
| Cloud AI Skin Screening | **Functional** (`POST /api/cases`) | Fully integrated via HTTPS multipart upload |
| Bilingual Results (EN + BN) | **Functional** (API returns both `en` & `bn`) | Full English & Bengali UI + API display |
| Doctor Review Status | **Functional** (`GET /api/cases/{case_id}`) | Polled/refreshed on consented cases |
| Screening History List | **No server list endpoint** (anonymous, no auth) | Stored locally as metadata + `case_id` (no raw skin images saved) |
| Nearby Hospital Finder | **Streamlit-only** (`map/hospital_finder.py` uses OpenStreetMap Overpass API + static DGHS fallback) | Flutter queries Overpass API directly with the same DGHS division fallback |
| PDF Referral Report | **Streamlit/Bot-only** (`pdf_gen/referral.py`) | Marked as unavailable in mobile (needs `GET /api/cases/{case_id}/pdf`) |
| Bengali Voice AI | **Streamlit/Bot-only** (`voice/pipeline.py`) | Marked as unavailable in mobile (needs `POST /api/voice/transcribe`) |
| Telemedicine (DocTime) | **Streamlit-only** (`telemedicine/doctime.py`) | Marked as unavailable in mobile |
| WhatsApp / Telegram Sync | **Webhook-only** (`/webhook/whatsapp`, `/webhook/telegram`) | Not applicable as direct mobile REST API |

---

## 4. Recommended Small Backend Additions (Future Work)

To unlock the remaining Streamlit-only features in the Flutter app without duplicating logic:
1. `GET /api/cases/{case_id}/pdf` — Return `application/pdf` generated by `pdf_gen/referral.py`.
2. `GET /api/hospitals?lat={lat}&lon={lon}` — Expose `map/hospital_finder.py` so mobile clients benefit from server-side caching.
3. `POST /api/voice/analyze` — Accept short audio clips and return Bengali transcript + matched `red_flags` via `voice/pipeline.py`.
4. Optional anonymous device token / session header for `GET /api/cases?device_id=...` if cross-device history is desired.
