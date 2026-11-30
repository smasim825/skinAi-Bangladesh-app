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
[![Download Android APK](https://img.shields.io/badge/Android_APK-Download-3DDC84?style=flat&logo=android&logoColor=white)](https://drive.google.com/drive/folders/12Uj6yC2TiutohgraEUkT2phbhUGSyBHb)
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
- **Android APK Download:** **[Download SkinAI APK (Google Drive)](https://drive.google.com/drive/folders/12Uj6yC2TiutohgraEUkT2phbhUGSyBHb)**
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

### 1. Home & Screening Intake
| 🏠 Home Dashboard | 🎙️ Voice Input | 📋 Patient Details | ⚠️ History & Safety Floor |
|:---:|:---:|:---:|:---:|
| <img src="assets/images/for%20readme/mockup_home.png" width="240" alt="Home Dashboard"/> | <img src="assets/images/for%20readme/mockup_voice_input.png" width="240" alt="Voice Input"/> | <img src="assets/images/for%20readme/mockup_patient_details.png" width="240" alt="Patient Details"/> | <img src="assets/images/for%20readme/mockup_patient_data.png" width="240" alt="Patient Data"/> |
| *Bilingual hub (`EN / বাংলা`)* | *Bengali & English voice intake* | *Structured clinical intake* | *History & red-flag safety floor* |

### 2. Photo Capture & AI Triage Output
| 📸 Skin Photo Capture | 🖼️ Lesion Photo Ready | 🧠 Screening Result (Tier 3) | 📄 Clinical Referral PDF |
|:---:|:---:|:---:|:---:|
| <img src="assets/images/for%20readme/mockup_skin_photo.png" width="240" alt="Skin Photo Capture"/> | <img src="assets/images/for%20readme/mockup_skin_photo_uploaded.png" width="240" alt="Skin Photo Uploaded"/> | <img src="assets/images/for%20readme/mockup_screening_result.png" width="240" alt="Screening Result"/> | <img src="assets/images/for%20readme/mockup_clinical_report_pdf.png" width="240" alt="Clinical Referral PDF"/> |
| *Camera/gallery & consent* | *EXIF-stripped lesion preview* | *Confidence, tier & rationale* | *Doctor-ready referral PDF* |

### 3. Bilingual Ask AI & Disease Insights
| 💬 Ask AI — Tinea (দাদ) | 💬 Ask AI — Eczema (এটোপিক) | 🗺️ Bangladesh Division Map |
|:---:|:---:|:---:|
| <img src="assets/images/for%20readme/mockup_ask_ai_tinea.png" width="280" alt="Ask AI Bangla Tinea"/> | <img src="assets/images/for%20readme/mockup_ask_ai_eczema.png" width="280" alt="Ask AI Bangla Eczema"/> | <img src="assets/images/for%20readme/mockup_division_map.png" width="280" alt="Bangladesh Division Map"/> |
| *Bangla RAG guidance for Tinea* | *Bangla care for Atopic Dermatitis* | *8-division caseload insights* |

### 4. Tele-Handoff, Offline AI & Research
| 🩺 DocTime & Hospitals | 👨‍⚕️ Phase 2 Specialists | 📊 Impact & Freemium | ⚙️ Offline Mode & Language | 📄 About & ICCIT 2026 Paper |
|:---:|:---:|:---:|:---:|:---:|
| <img src="assets/images/for%20readme/mockup_doctime_hospitals.png" width="220" alt="DocTime Tele-Handoff"/> | <img src="assets/images/for%20readme/mockup_phase2_specialists.png" width="220" alt="BMDC Dermatologist Network"/> | <img src="assets/images/for%20readme/mockup_impact_freemium.png" width="220" alt="Impact and Business Model"/> | <img src="assets/images/for%20readme/mockup_offline_settings.png" width="220" alt="Offline Mode and Settings"/> | <img src="assets/images/for%20readme/mockup_about_research.png" width="220" alt="About SkinAI and Research Paper"/> |
| *PDF referral & DGHS/OSM map* | *BMDC dermatologist roadmap* | *Emergency Tier 3 always free* | *Offline AI pack & `EN/বাংলা`* | *`BD-SkinNet` paper PDF viewer* |

---

## 📡 Banglalink AppLink Integration (`APP_019235`)

<p align="left">
  <img src="assets/images/banglalink.png" height="38" alt="Banglalink"/>
  &nbsp;&nbsp;&nbsp;
  <img src="assets/images/applink.png" height="38" alt="AppLink"/>
</p>

SkinAI integrates **two Banglalink AppLink APIs** following the official [`Applink-as-a-skill`](https://github.com/hSenidMobileCPaaS/Applink-as-a-skill) specification, with a dedicated in-app activation & SMS card on the Home screen:

<table>
  <tr>
    <td width="340" align="center" valign="top">
      <img src="assets/images/for%20readme/mockup_applink_sms.png" width="320" alt="In-App Banglalink AppLink SMS Card"/>
      <br/>
      <sub><em>In-app Banglalink SMS card (<code>21213</code>)</em></sub>
    </td>
    <td valign="top">
      <p><strong>1. SMS API (MO + MT) — <code>POST /api/sms</code></strong></p>
      <ul>
        <li>Validates <code>applicationId</code> and deduplicates <code>requestId</code> (600s window).</li>
        <li>Returns <code>{"statusCode": "S1000", "statusDetail": "Success"}</code> immediately.</li>
        <li>Dispatches bilingual RAG/Groq replies via FastAPI <code>BackgroundTasks</code> (<code>encoding: "0"</code>, <code>tel:880...</code>).</li>
      </ul>
      <p><strong>2. Subscription API — <code>POST /api/subscription</code></strong></p>
      <ul>
        <li>Handles daily <strong>1.00 BDT/day</strong> subscription (<code>START skinai</code> → <code>A</code> on <code>21213</code>).</li>
        <li>Redacts credentials before logging and acknowledges with <code>S1000</code>.</li>
      </ul>
      <p><strong>3. Request Flow</strong></p>
      <pre>
User ("skinai দাদ") ──▶ AppLink (21213)
  ──▶ skinai-bd-api.vercel.app/api/sms
  ──▶ Modal FastAPI (/api/sms)
        ├── ACK: {"statusCode": "S1000"}
        └── Async: RAG + Groq ──▶ MT SMS
      </pre>
      <p><strong>Schema Verification:</strong> Tested end-to-end against <code>Applink-as-a-skill</code> (<code>mock-applink.mjs</code>) with <code>verdict: OK</code>.</p>
    </td>
  </tr>
</table>

---

## 🧠 Published Research & AI Architecture (`BD-SkinNet` · IEEE ICCIT 2026)

SkinAI Bangladesh is backed by peer-reviewed academic research accepted at the **2026 29th International Conference on Computer and Information Technology (ICCIT)** (*18–20 December 2026, Cox's Bazar, Bangladesh*):

- **Title:** *BD-SkinNet: Diffusion Augmented Multi-Scale CBAM Swin Transformer for Bangladeshi Clinical Skin Disease Classification*
- **Author:** Mohammad Rafiur Rahman (*Dept. of Mechanical Engineering, CUET*)
- **Why It Matters:** Western dermoscopy models (HAM10000/ISIC, Fitzpatrick I–III) fail on Bangladeshi ambient-light clinical photos (Fitzpatrick IV–VI).
- **Unified Bangladeshi Corpus:** Merged `SkinDiseaseBD` + `SkinDisNet` (3,322 real images across 3 Bangladeshi medical institutions) + 1,039 Stable Diffusion v1.5 synthetic images for minority classes.
- **Architecture:** `swin_base_patch4_window7_224` + stage-wise **CBAM** attention + 1,920-d multi-scale aggregation.
- **Evaluated Results (499-image test set):** **92.37% Accuracy** · **0.9246 Macro F1** · **0.9937 AUC-ROC** · **0.9103 Cohen's κ** (outperforming 15 baselines).
- **Covered Classes:** Atopic Dermatitis, Contact Dermatitis, Eczema, Scabies, Seborrheic Dermatitis, Tinea (Ringworm), and Vitiligo.

<p align="center">
  <a href="assets/docs/bd_skinnet_research.pdf">
    <img src="assets/images/for%20readme/paper_page1.png" width="480" alt="BD-SkinNet ICCIT 2026 Research Paper Page 1"/>
  </a>
  <br/>
  <em><a href="assets/docs/bd_skinnet_research.pdf">📄 Click to Read Full ICCIT 2026 Paper (PDF)</a></em>
</p>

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
└── pubspec.yaml
```
