# GoHack (ReliefLink) Project Log & History

## 1. Project Overview & Requirements
**Project Name:** GoHack / ReliefLink (Placeholder)
**Goal:** A disaster-relief coordination platform designed to eliminate the gap between field needs and volunteer response. It transforms unstructured paper/field data into actionable, geo-tagged tasks and automatically routes them to the correct volunteers.

**Core Features (Prioritized):**
- **P0:** OCR ingestion (photo of paper form to structured data)
- **P0:** Interactive heatmap dashboard for admins
- **P0:** Auto-match & notify nearest qualified volunteers
- **P0:** Volunteer accept/decline task flow
- **P0:** Task status tracking (Pending -> Active -> Resolved)
- **P0:** Role-based login (Admin, Volunteer, Field Worker)
- **P1/P2:** WhatsApp chatbot for field workers, Manual quick-entry form, Analytics panel

**Tech Stack:**
- **Frontend:** Flutter (Web for Admin Dashboard, Mobile for Volunteer App)
- **Backend:** Python + FastAPI
- **Database:** Firestore (primary/real-time) + PostgreSQL (analytics)
- **AI/ML:** Google Cloud Vision API (OCR) + Gemini 1.5 Flash API (NLP Structuring)
- **Other:** Google Maps Platform, Firebase Auth, Twilio Sandbox (WhatsApp)

---

## 2. Chronological Progress & Implementation Details

### Early Development & Scaffolding
- Initialized the Flutter frontend for both web and mobile experiences.
- Set up the FastAPI backend and defined the core Pydantic models (`need_model.py`).
- Configured Docker (`Dockerfile`, `.dockerignore`) and `requirements.txt` for the Python backend.
- Defined Firestore security rules and structured the database collections (`users`, `needs`, `tasks`).

### April 16, 2026: Volunteer Workflow Implementation
- **Goal:** Complete the end-to-end volunteer response flow.
- **Frontend:** Built `VolunteerScreen` using a `StreamBuilder` for real-time Firestore updates. Created `TaskDetailScreen` for volunteers to view and accept tasks.
- **Backend:** Added the `/nearby-needs` endpoint to fetch pending needs.

### April 18, 2026: Real-World OCR Backend Integration
- **Goal:** Replace simulated data with a live OCR pipeline.
- **Implementation:** Integrated Google Cloud Vision API into the FastAPI backend.
- **Logic:** Keyword-based categorization — "Water/Hungry/Food" → Food (urgency 4), "Help/Injury" → Medical (urgency 5).
- **Verification:** Successfully ran backend alongside Flutter Web app.

### April 27, 2026: All Logged Errors Resolved
- Fixed Firebase credential path in backend
- Added CORS middleware to FastAPI (resolved blank screen)
- Added `python-multipart` to requirements
- Implemented `/match/{need_id}` scoring endpoint
- Implemented real Firestore write in `TaskDetailScreen`
- Improved Admin OCR loading UX with stage-based feedback

---

## 3. Errors, Mistakes & Troubleshooting

### 1. ✅ FIXED — Blank White Screen Bug (April 18 → Fixed April 27)
- **Root Causes Found:**
  1. **No CORS middleware** on FastAPI — browser blocked all cross-origin requests from Flutter Web, causing silent failures that left the screen blank.
  2. **Wrong Firebase credential path** in `backend/main.py` — was `path/to/serviceAccountKey_PLACEHOLDER.json`; the actual file `my-key.json` sat in the same directory unused.
- **Fixes Applied:**
  - Added `CORSMiddleware` to `backend/main.py` (allows all origins; tighten before production).
  - Fixed the credential path to `"my-key.json"`.
  - **File changed:** `backend/main.py`

### 2. ✅ FIXED — OCR Processing Latency / Poor UX (April 27)
- **The Mistake:** Admin screen showed only a bare `CircularProgressIndicator` with no label during the entire OCR pipeline (can take up to ~30 seconds), making it look frozen.
- **Fix Applied:** Replaced single spinner with a three-stage labeled loader:
  - Stage 1: `"Uploading image…"`
  - Stage 2: `"Extracting text with Vision API…"`
  - Stage 3: `"Saving to database…"`
- **File changed:** `lib/src/screens/admin_screen.dart`

### 3. ✅ FIXED — Volunteer Matching Algorithm Never Implemented (April 27)
- **The Mistake:** The PRD defined a weighted scoring formula (50% proximity, 35% skill match, 15% vehicle), but no `/match/{need_id}` endpoint existed in the backend.
- **Fix Applied:** Implemented the full endpoint in `backend/main.py`:
  ```python
  score = (1 / distance_km) * 0.50
        + skill_match        * 0.35
        + has_vehicle        * 0.15
  ```
  Uses Haversine distance, fetches all `is_available == true` volunteers from Firestore, returns top-5 sorted by score.
- **File changed:** `backend/main.py`

### 4. ✅ SCOPED — WhatsApp API Verification Oversight
- **The Mistake:** Planned to use the official WhatsApp Business API; Meta approval takes days/weeks — incompatible with the hackathon timeline.
- **Resolution:** Scoped to Twilio Sandbox for demo. No code change needed; webhook endpoint (`/webhook/whatsapp`) deferred to post-demo.

### 5. ✅ FIXED — Unresolved TODO in TaskDetailScreen (April 27)
- **The Mistake:** The "Accept Task" button had `// TODO: Update Firestore status to 'in-progress' here.` and only printed a mock message — no real data was written.
- **Fix Applied:** Converted `TaskDetailScreen` to a `StatefulWidget`. The button now calls `FirebaseFirestore.instance.collection('needs').doc(taskId).update({'status': 'in-progress'})`. Shows a loading spinner on the button during the write, and success/error SnackBars on completion.
- **File changed:** `lib/src/screens/task_detail_screen.dart`

### 6. ✅ FIXED — Missing `python-multipart` Dependency (April 27)
- **The Mistake:** FastAPI's `UploadFile` requires `python-multipart` to parse multipart form data. It was missing from `requirements.txt`, causing the `/process-report` endpoint to fail silently on fresh installs.
- **Fix Applied:** Added `python-multipart` to `backend/requirements.txt`.

---

## 4. Files Changed (April 27 Fix Session)

| File | Change |
|---|---|
| `backend/main.py` | CORS, correct Firebase key path, `/match/{need_id}` endpoint |
| `backend/requirements.txt` | Added `python-multipart` |
| `lib/src/screens/admin_screen.dart` | Stage-based loading UX |
| `lib/src/screens/task_detail_screen.dart` | Real Firestore write on accept |

---
*Log last updated: April 27, 2026. All errors from the original log have been resolved.*
