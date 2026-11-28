<p align="center">
  <img src="assets/images/for%20readme/banner.png" width="100%" alt="SkinAI Bangladesh — AI Skin Screening at Your Fingertips"/>
</p>

# SkinAI Bangladesh — AI Dermatological Screening, Triage & Banglalink SMS Platform

### 🚀 AppQuest 2.0 | Banglalink
- **Team Name:** **CUET_AI_Masaar**
- **Theme & Category:** **Theme 2: Human Potential, Health & Society** · **04 — Healthcare, MedTech & Longevity**
- **AppLink App:** **SkinAI** (`APP_019235`)

#### 👥 Team Members & Roles (`CUET_AI_Masaar`)
| Member | Role |
| :--- | :--- |
| **Sayed Mohammed Asim** | Team Lead, App & Frontend Developer |
| **Mahmudul Hasan Nabil** | Backend Developer & RAG System Designer |
| **Mohammad Rafiur Rahman** | Core Idea Giver, AI/ML Engineer & Author of [`BD-SkinNet` (ICCIT 2026)](assets/docs/bd_skinnet_research.pdf) |

---

[![Live Web App](https://img.shields.io/badge/Live_Web_App-skinai--bangladesh.vercel.app-0f766e?style=flat&logo=vercel&logoColor=white)](https://skinai-bangladesh.vercel.app/)
[![Modal AI API](https://img.shields.io/badge/Cloud_API-Modal_FastAPI-16a34a?style=flat&logo=fastapi&logoColor=white)](https://smasim825--skinai-bd-fastapi-app.us-east.modal.run)
[![Banglalink AppLink](https://img.shields.io/badge/Banglalink_AppLink-SMS_%2B_Subscription-f37021?style=flat)](https://skinai-bd-api.vercel.app)
[![Research Paper](https://img.shields.io/badge/Research-ICCIT_2026_PDF-0B3D91?style=flat)](assets/docs/bd_skinnet_research.pdf)

### Tech Stack

[![Flutter](https://img.shields.io/badge/Flutter-3.47%2B-02569B?style=flat&logo=flutter&logoColor=white)]()
[![Dart](https://img.shields.io/badge/Dart-3.10%2B-0175C2?style=flat&logo=dart&logoColor=white)]()
[![Python](https://img.shields.io/badge/Python-3.11-3776AB?style=flat&logo=python&logoColor=white)]()
[![FastAPI](https://img.shields.io/badge/FastAPI-Backend-009688?style=flat&logo=fastapi&logoColor=white)]()
[![PyTorch](https://img.shields.io/badge/PyTorch-BD--SkinNet-EE4C2C?style=flat&logo=pytorch&logoColor=white)]()
[![ONNX & CoreML](https://img.shields.io/badge/Offline_AI-ONNX_%2B_CoreML-5A0FC8?style=flat)]()
[![Groq](https://img.shields.io/badge/Bilingual_RAG-Groq_LLM-f55036?style=flat)]()
[![Modal](https://img.shields.io/badge/Serverless-Modal-22c55e?style=flat)]()
[![Vercel](https://img.shields.io/badge/Edge_Proxy-Vercel-000000?style=flat&logo=vercel&logoColor=white)]()

```text
flutter · dart · ios · android · web · fastapi · pytorch · swin-transformer · cbam · banglalink-applink · sms-api · subscription-api · rag · groq · modal · vercel · bangladesh-healthcare
```

### Live Endpoints & Demo

- **Live Web App:** **[https://skinai-bangladesh.vercel.app/](https://skinai-bangladesh.vercel.app/)**
- **Modal AI & Webhook Backend:** `https://smasim825--skinai-bd-fastapi-app.us-east.modal.run`
- **Banglalink AppLink Webhook Proxy:** `https://skinai-bd-api.vercel.app`

---

### Problem Statement & Solution

Skin diseases account for roughly **12–15% of outpatient visits** at rural health complexes in Bangladesh, yet dermatologists are heavily concentrated in major cities. Patients frequently delay care, rely on unverified advice, or misuse over-the-counter steroid creams—worsening fungal infections (*tinea incognito*) and chronic dermatitis.

**SkinAI Bangladesh** delivers accessible, preliminary dermatological screening and bilingual (**বাংলা & English**) guidance across **three channels**:
1. **Flutter Mobile App (iOS & Android):** Bilingual clinical screening (`BD-SkinNet`), voice/text symptom intake, red-flag safety floor, division-level disease insights, nearby DGHS/OpenStreetMap hospitals, and downloadable offline AI packs.
2. **Web Platform ([skinai-bangladesh.vercel.app](https://skinai-bangladesh.vercel.app/)):** Browser-accessible screening, triage, and skin health guide with zero installation.
3. **Banglalink AppLink SMS & Subscription (`APP_019235`):** Feature-phone and low-connectivity access—users text `skinai <question>` in Bangla or English to receive concise RAG-powered guidance via SMS at **1.00 BDT/day** carrier billing.

---

## 📱 App Interface & Visual Tour

### 1. Home & 3-Step Clinical Screening Flow
Guided bilingual triage combining voice/text symptoms, structured patient history with red-flag safety checks, and EXIF-stripped lesion photo capture.

| 🏠 Home Dashboard (`EN / বাংলা`) | 🎙️ Step 1: Voice & Symptom Input | 📋 Step 2: Patient History & Safety Floor | 📸 Step 3: Skin Photo Capture |
|:---:|:---:|:---:|:---:|
| <img src="assets/images/for%20readme/IMG_6288.PNG" width="100%" alt="Home Dashboard"/> | <img src="assets/images/for%20readme/IMG_6289.PNG" width="100%" alt="Voice Input"/> | <img src="assets/images/for%20readme/IMG_6290.PNG" width="100%" alt="Patient Data and Warning Signs"/> | <img src="assets/images/for%20readme/IMG_6291.PNG" width="100%" alt="Skin Photo Capture"/> |
| *Bilingual hub, quick actions & condition library* | *Bengali/English voice & quick symptom input* | *Structured intake + fever/bleeding/pain safety floor* | *Camera/gallery upload + optional clinician consent* |

---

### 2. Bilingual Ask AI & Bangladesh Disease Insights
Evidence-grounded Bangla dermatological Q&A powered by RAG + Groq, alongside division-level caseload visualization across all 8 divisions of Bangladesh.

| 💬 Ask AI — Tinea (দাদ) in Bangla | 💬 Ask AI — Atopic Dermatitis (এটোপিক) | 🗺️ Bangladesh Prevalence & Division Map |
|:---:|:---:|:---:|
| <img src="assets/images/for%20readme/IMG_6292.PNG" width="100%" alt="Ask AI Bangla Tinea"/> | <img src="assets/images/for%20readme/IMG_6293.PNG" width="100%" alt="Ask AI Bangla Eczema"/> | <img src="assets/images/for%20readme/IMG_6294.PNG" width="100%" alt="Bangladesh Disease Insights Map"/> |
| *Actionable Bangla guidance for fungal infections* | *Flare prevention & skincare guidance in Bangla* | *Interactive 8-division map with burden levels* |

---

### 3. Telemedicine Roadmap, Offline AI & Research Attribution
Seamless handoff to real clinicians, sustainable micro-pricing, downloadable offline AI packs, and transparent academic grounding.

| 🩺 DocTime Handoff & Hospitals | 👨‍⚕️ Phase 2 Dermatologist Network | 📊 Impact & Freemium Model |
|:---:|:---:|:---:|
| <img src="assets/images/for%20readme/IMG_6295.PNG" width="100%" alt="DocTime Tele-Handoff"/> | <img src="assets/images/for%20readme/IMG_6296.PNG" width="100%" alt="BMDC Dermatologist Network"/> | <img src="assets/images/for%20readme/IMG_6297.PNG" width="100%" alt="Impact and Business Model"/> |
| *PDF referral handoff + OpenStreetMap/DGHS hospitals* | *BMDC-registered specialist directory roadmap* | *Freemium access; emergency Tier 3 never paywalled* |

| ⚙️ Offline Mode & Language Settings | 📄 About & ICCIT 2026 Research Paper |
|:---:|:---:|
| <img src="assets/images/for%20readme/IMG_6298.PNG" width="100%" alt="Offline Mode and Settings"/> | <img src="assets/images/for%20readme/IMG_6299.PNG" width="100%" alt="About SkinAI and Research Paper"/> |
| *Downloadable offline AI pack & instant `EN/বাংলা` switch* | *Credits `BD-SkinNet` (ICCIT 2026) with in-app PDF viewer* |

---

## 📡 Banglalink AppLink Integration (`APP_019235`)

SkinAI integrates **two Banglalink AppLink APIs** following the official [`Applink-as-a-skill`](https://github.com/hSenidMobileCPaaS/Applink-as-a-skill) specification:

| API | Endpoint | Behavior |
| :--- | :--- | :--- |
| **SMS API (MO + MT)** | `POST /api/sms` | Validates `applicationId`, deduplicates `requestId` (600s window), returns `{"statusCode": "S1000", "statusDetail": "Success"}` immediately, and dispatches bilingual RAG/Groq replies asynchronously via FastAPI `BackgroundTasks` with `"encoding": "0"` and `tel:880...` normalization. |
| **Subscription API** | `POST /api/subscription` | Handles daily **1.00 BDT/day** Banglalink subscription events, redacts credentials before logging, and acknowledges with `S1000`. |

```text
Banglalink User (SMS: "skinai দাদ")
        │
        ▼
  Banglalink AppLink Gateway ──▶ https://skinai-bd-api.vercel.app/api/sms
                                         │ (Edge Proxy)
                                         ▼
                          Modal FastAPI (/api/sms)
                            ├── 1. Immediate ACK: {"statusCode": "S1000"}
                            └── 2. BackgroundTasks: RAG + Groq (Bangla/EN)
                                         │
                                         ▼
                          AppLink MT SMS (/sms/send) ──▶ User Handset
```

- **Schema Verification:** Tested end-to-end against `Applink-as-a-skill` (`mock-applink.mjs`) with **`verdict: OK`** (`problems: []`, `warnings: []`).

---

## 🧠 AI Architecture & Research (`BD-SkinNet`)

- **Model:** `BD-SkinNet` — Swin Transformer (`swin_base_patch4_window7_224`) + stage-wise **CBAM** attention + 1,920-d multi-scale feature aggregation, trained on a unified 3,322-image Bangladeshi clinical corpus (`SkinDiseaseBD` + `SkinDisNet`) with Stable Diffusion v1.5 minority-class augmentation.
- **Evaluated Performance (499-image held-out test set):**
  - **Accuracy:** `92.37%` | **Macro F1:** `0.9246` | **AUC-ROC:** `0.9937` | **Cohen's κ:** `0.9103`
- **Covered Classes (7 Conditions + Normal):** Atopic Dermatitis, Contact Dermatitis, Eczema, Scabies, Seborrheic Dermatitis, Tinea (Ringworm), and Vitiligo.
- **Full Paper:** [`assets/docs/bd_skinnet_research.pdf`](assets/docs/bd_skinnet_research.pdf) — *Mohammad Rafiur Rahman, Dept. of Mechanical Engineering, CUET (ICCIT 2026)*.

> **Medical Disclaimer:** SkinAI provides preliminary AI-assisted skin health screening and educational guidance only. It is **not** a medical diagnosis. Always consult a qualified physician or dermatologist for clinical decisions.

---

## 📁 Repository Structure

```text
skinAi-Bangladesh-app/
├── assets/
│   ├── docs/bd_skinnet_research.pdf   # ICCIT 2026 research paper
│   ├── images/for readme/             # Hero banner & iOS app screenshots
│   └── rag/offline_knowledge.json     # Offline dermatology knowledge base
├── backend/
│   ├── deploy/
│   │   ├── modal_app.py               # Modal serverless FastAPI deployment
│   │   └── vercel_proxy/vercel.json   # Vercel edge proxy for AppLink webhooks
│   ├── model/                         # BD-SkinNet inference, ONNX/CoreML export & Groq LLM
│   ├── rag/                           # Bilingual dermatology RAG retriever
│   └── webhook/server.py              # FastAPI server + AppLink SMS & Subscription handlers
├── lib/                               # Flutter app (feature-based architecture)
│   ├── core/                          # Config, Dio network client, GoRouter, theme, EN/BN l10n
│   └── features/                      # Home, Screening, Ask AI, Insights, Hospitals, Profile
├── scripts/                           # Local dev & launch scripts
├── BACKEND_INTEGRATION.md             # Backend API contract
└── pubspec.yaml
```

---

## 🛠️ Quickstart

### Flutter App (Mobile & Web)
```bash
git clone https://github.com/smasim825/skinAi-Bangladesh-app.git
cd skinAi-Bangladesh-app
flutter pub get
cp .env.example .env
flutter run --dart-define-from-file=.env
```

### Backend & AppLink Webhooks (Local / Modal)
```bash
cd backend
pip install -r requirements.txt
uvicorn webhook.server:app --host 0.0.0.0 --port 8000
```
