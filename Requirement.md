Phase 1: Product Requirement Document (PRD)
Core Philosophy
A disaster-relief coordination platform that eliminates the gap between field needs and volunteer response. It transforms unstructured paper/field data into actionable, geo-tagged tasks — and routes them to the right volunteer automatically.
Name idea: ReliefLink (placeholder)
________________________________________
Features List
#	Feature	Priority
1	OCR ingestion — photo of paper form → structured data	P0
2	Interactive heatmap dashboard for admins	P0
3	Auto-match + notify nearest qualified volunteers	P0
4	Volunteer accept/decline task flow	P0
5	WhatsApp chatbot for field workers	P1
6	Manual quick-entry form (admin fallback)	P1
7	Task status tracking (Pending → Active → Resolved)	P0
8	Role-based login (Admin / Volunteer / Field Worker)	P0
9	Analytics panel for admins (Pandas-backed)	P2
________________________________________
Anti-Features (What this app does NOT do)
•	No payment/donation processing
•	No direct public-facing signup (accounts created by admins only)
•	No offline-first sync (low-bandwidth handled via WhatsApp only)
•	No hospital/medical triage decisions (app assists humans, not replaces)
________________________________________
Edge Cases
Scenario	Handling
OCR fails / low image quality	Flag for manual admin review queue
No volunteers available nearby	Widen radius in 5km steps, then SMS broadcast
Volunteer goes offline mid-task	Auto-reassign after 30min timeout
Duplicate field reports for same location	Dedup check via lat/lng + timestamp window
WhatsApp message in regional language	Cloud Translation API before NLP parsing
________________________________________
Constraints
•	Team: 4 people
•	Deadline: April 24 (≈10 days)
•	Budget: Free tier / Google Solution Challenge credits
•	Complexity limit: No custom ML models — use Google APIs only
•	Platform: Web dashboard (admin) + Mobile app (volunteer) via Flutter
________________________________________
⚠️ 3 Critical Flaws I'm Flagging
1.	The 10-second OCR promise is risky. Cloud Vision API + your NLP structuring + Firestore write + push notification is a 4-step chain. Under load or poor image quality, this will breach 10s. Set expectation to ~30s or build a "processing…" state clearly in UI.
2.	Volunteer matching has no fallback definition. "Closest + most qualified" — what wins if a highly skilled volunteer is 20km away vs. an unskilled one 2km away? You need a scoring formula defined before coding, or the algorithm will be arbitrary.
3.	WhatsApp API is not free and needs business verification. For a hackathon demo, Twilio's sandbox is fine, but real deployment needs Meta approval (takes days-weeks). Scope this as "demo-ready" not "production-ready."


 
Phase 2: App Flow Document
________________________________________
User Journey by Role
🔴 Flow 1: Admin / Dispatcher
LOGIN
  └─► Dashboard (Heatmap view)
        ├─► [No data yet] → Empty state: "Upload first report or use quick-entry"
        │
        ├─► INGEST DATA
        │     ├─► Option A: Upload photo of paper form
        │     │     ├─► Processing state ("Extracting data…")
        │     │     ├─► [OCR fails] → Manual review queue → Admin edits → Confirm
        │     │     └─► [OCR success] → Structured preview → Admin confirms → Pin drops on map
        │     │
        │     ├─► Option B: Quick-entry form (manual)
        │     │     └─► Fill fields → Submit → Pin drops on map
        │     │
        │     └─► Option C: WhatsApp report arrives (auto-ingested)
        │           └─► Appears in "Pending Review" queue → Admin confirms → Pin on map
        │
        ├─► REVIEW NEEDS (Map pins by urgency: Red / Yellow / Green)
        │     └─► Click pin → Need detail card
        │           ├─► [No volunteers matched] → Widen radius / manual assign
        │           └─► [Volunteers matched] → See suggested list → Approve dispatch
        │
        └─► TRACK ACTIVE TASKS
              ├─► Pending → Accepted → In Progress → Resolved
              └─► [Timeout 30min, no accept] → Auto-reassign → Admin notified

🔵 Flow 2: Volunteer
ONBOARDING (Admin creates account)
  └─► Volunteer receives invite link → Sets password → Fills profile
        └─► Skills (Medical / Logistics / Food / Construction)
        └─► Vehicle (Yes/No)
        └─► Location permission → Stored as geohash

IDLE STATE (Waiting)
  └─► Receives Push Notification / WhatsApp alert
        └─► Task card: Location, Need type, Urgency, ETA
              ├─► [DECLINE] → Task sent to next matched volunteer
              └─► [ACCEPT] → Task locked to this volunteer
                    └─► Navigation opens (Google Maps deep link)
                          └─► On arrival → Mark "In Progress"
                                └─► On finish → Mark "Resolved" + optional photo proof
                                      └─► Back to IDLE STATE
🟢 Flow 3: Field Worker (WhatsApp)
Field worker texts WhatsApp number
  └─► Bot replies: "Reply with: NEED [location] [type] [urgency 1-5]"
        └─► [Valid format] → Auto-parsed → Sent to Admin review queue
        └─► [Invalid format] → Bot sends format guide again
        └─► [Unrecognized language] → Translate → Parse → Queue






Phase 3: Design Document
Layout Hierarchy
Top Nav: Logo | Active Tasks Count | Alerts Bell | Profile
─────────────────────────────────────────────────────
Left Sidebar (240px)    │  Main Area (flex)
                 `     `	            │
 - Dashboard (map)      │  [Map takes 70% height]
 - Needs Queue              │  [Bottom panel: Task cards list]
 - Volunteers                    │
 - Analytics          	            │
 - Settings                          │
Volunteer Mobile App
Bottom Nav: Home | My Task | History | Profile
─────────────────────────────────────────────
Full screen per section
No sidebar — mobile first

Color Palette
Role	Primary	Accent	Background	Meaning
Admin Web	#1A73E8 (Google Blue)	#F29900 (Amber)	#F8F9FA	Trust + urgency
Volunteer App	#1A73E8	#34A853 (Green)	#FFFFFF	Action + completion
Urgency Colors (Universal)
•	🔴 #D93025 — Critical
•	🟡 #F29900 — High
•	🟢 #34A853 — Moderate
________________________________________
Component Behavior Decisions
Situation	Component Choice	Reason
OCR upload + preview	Modal	Keeps admin on map context
Need detail (pin click)	Side drawer	Non-blocking, map stays visible
Approve volunteer dispatch	Inline confirm button	Reduces clicks
Task accept/decline (volunteer)	Full screen card	High-stakes, needs focus
Analytics charts	New page	Heavy content, separate context
Error / OCR fail	Toast + queue badge	Non-blocking alert
Reassignment alert	Push notification + red badge	Urgency
________________________________________
Screen-by-Screen Intent
1. Login (All roles)
•	Google Sign-In button (primary)
•	Email/password fallback
•	No public self-signup — admin invite only
2. Admin Dashboard (Main)
•	Google Maps fills center
•	Heatmap layer toggle (on by default)
•	Pins clustered when zoomed out, expand on zoom
•	Floating "+ Add Need" button (bottom right)
•	Bottom tray: scrollable task cards sorted by urgency
3. OCR Upload Modal
•	Drag & drop or camera capture
•	Live preview of uploaded image
•	"Extracting…" skeleton loader
•	Extracted fields shown as editable form
•	"Confirm & Plot" CTA button
4. Volunteer Task Card (Mobile)
•	Full bleed urgency color header
•	Need type icon + description
•	Distance + ETA
•	Large ACCEPT (green) / DECLINE (grey) buttons
•	No other distractions on screen
5. Needs Queue (Admin)
•	Table: Location | Type | Urgency | Status | Assigned To
•	Filter by urgency / status
•	Bulk actions: Reassign, Archive
________________________________________
Design Inspirations
Reference	What to borrow
Google Crisis Map	Map-first layout, pin clustering
Uber Driver App	Task accept/decline card UX
Linear.app	Clean queue/table management
Google Material 3	Component library (Flutter default)
________________________________________
Typography & Spacing
•	Font: Google Sans (matches GCP ecosystem)
•	Base spacing unit: 8px grid
•	Border radius: 12px cards, 8px buttons
•	Icons: Material Symbols (built into Flutter)












	Phase 4: Back-End Document	
(a) Tech Stack
Layer	Choice	Why
Frontend	Flutter (Web + Mobile)	Single codebase, Material 3 built-in, Google ecosystem fit
Backend	Python + FastAPI	Async, fast, ideal for OCR pipelines + matching algorithm
Database	Firestore (primary) + PostgreSQL (analytics)	Firestore for real-time state, Postgres for structured analytics queries
Auth	Firebase Auth	Google Sign-In out of box, role claims via custom tokens
OCR	Google Cloud Vision API	Handwriting detection, no custom model needed
NLP Structuring	Gemini 1.5 Flash API	Extract structured fields from raw OCR text cheaply
Maps	Google Maps Platform	Geocoding, heatmaps, distance matrix for matching
Notifications	Firebase Cloud Messaging	Push to Flutter mobile app
WhatsApp	Twilio Sandbox (demo)	Low-bandwidth field worker input
Hosting	Cloud Run (FastAPI) + Firebase Hosting (Flutter Web)	Serverless, scales to zero, free tier friendly

(b) Database Schema
Firestore Collections (Real-time)

users/
  {uid}
    role: "admin" | "volunteer" | "field_worker"
    name: string
    phone: string
    skills: ["medical", "logistics", "food", "construction"]
    has_vehicle: boolean
    location: GeoPoint
    geohash: string
    is_available: boolean
    created_at: timestamp

needs/
  {need_id}
    title: string
    type: "food" | "medical" | "shelter" | "logistics"
    urgency: 1-5
    description: string
    location: GeoPoint
    geohash: string
    address: string
    status: "pending_review" | "active" | "assigned" | "resolved"
    source: "ocr" | "manual" | "whatsapp"
    raw_ocr_text: string
    image_url: string
    created_by: uid
    assigned_to: uid | null
    created_at: timestamp
    resolved_at: timestamp | null

tasks/
  {task_id}
    need_id: string
    volunteer_id: uid
    status: "notified" | "accepted" | "in_progress" | "resolved" | "timed_out"
    notified_at: timestamp
    accepted_at: timestamp | null
    resolved_at: timestamp | null
    proof_image_url: string | null
PostgreSQL Tables (Analytics)
sql
-- Aggregated snapshots, not real-time
needs_log (id, need_type, urgency, location, resolved_hours, created_at)
volunteer_log (id, volunteer_id, tasks_completed, avg_response_min, month)
________________________________________
(c) API Endpoints
AUTH
POST   /auth/verify-token        → Validate Firebase token, return role

NEEDS
POST   /needs/ocr-upload         → Image → Vision API → Gemini → structured need
POST   /needs/manual             → Direct form submission
GET    /needs/                   → List all needs (admin, filtered)
PATCH  /needs/{id}/confirm       → Admin confirms OCR result → plots on map
PATCH  /needs/{id}/resolve       → Mark resolved

MATCHING
POST   /match/{need_id}          → Run matching algo → return top 5 volunteers
POST   /dispatch/{need_id}       → Send notifications to matched volunteers

TASKS
GET    /tasks/my                 → Volunteer's active task
PATCH  /tasks/{id}/accept        → Volunteer accepts
PATCH  /tasks/{id}/decline       → Volunteer declines → trigger re-match
PATCH  /tasks/{id}/complete      → Mark done + optional proof upload

VOLUNTEERS
GET    /volunteers/available     → Admin view of available pool
PATCH  /volunteers/location      → Update volunteer geolocation

WEBHOOKS
POST   /webhook/whatsapp         → Twilio inbound message handler

ANALYTICS
GET    /analytics/summary        → Pandas-generated stats for admin panel
________________________________________
(d) Matching Algorithm Logic
# Scoring formula (answers Phase 1 flaw #2)

score = (
  (1 / distance_km) * 0.5              # 50% weight — proximity
  + skill_match_score  * 0.35    # 35% weight — has required skill
  + has_vehicle        * 0.15            # 15% weight — if need requires transport
)
# Top 5 scores → dispatched simultaneously
# First to accept → task locked, rest notified "task filled"
________________________________________
(e) Data Flow (OCR Pipeline)
Admin uploads image
  └─► Cloud Storage (raw image saved)
        └─► FastAPI calls Vision API
              └─► Raw text returned
                    └─► Gemini Flash: "Extract: type, urgency, location, description"
                          └─► Structured JSON returned
                                └─► Admin confirms in modal
                                      └─► Written to Firestore /needs
                                            └─► Matching endpoint triggered
                                                  └─► FCM + WhatsApp notifications sent
________________________________________


Phase 5: Security Architecture & Checklist
(a) Vulnerability Audit — App-Specific Weak Points
Risk	Scenario	Mitigation
Broken Access Control	Volunteer calls GET /needs/ and sees all admin data	Enforce role claims on every endpoint, not just login
Horizontal Privilege Escalation	Volunteer A accepts/resolves Volunteer B's task	Verify task.volunteer_id == requesting uid server-side
OCR Prompt Injection	Attacker writes malicious text on paper form → manipulates Gemini prompt	Sanitize OCR output before passing to Gemini, use strict JSON schema response
Fake Location Spoofing	Volunteer fakes GPS to appear nearest	Log location history, flag impossible speed jumps (>120km/h between pings)
WhatsApp Webhook Spoofing	Attacker posts fake field reports to /webhook/whatsapp	Validate Twilio signature header on every inbound request
Image Upload Abuse	Attacker uploads malware disguised as field report photo	Validate MIME type server-side, scan via Cloud Storage virus detection, reject non-image
Admin Account Takeover	Attacker compromises one admin → controls all dispatches	Enforce MFA for admin role, alert on new device login
________________________________________
(b) Auth Rules
Role-Based Access Control (RBAC)
Firebase Custom Claims:
  role: "admin" | "volunteer" | "field_worker"

Endpoint Access Matrix:
─────────────────────────────────────────────────
Endpoint                  │ admin │ volunteer │ field_worker
─────────────────────────────────────────────────
GET  /needs/              │  ✅   │    ❌     │     ❌
POST /needs/ocr-upload    │  ✅   │    ❌     │     ❌
POST /match/{need_id}     │  ✅   │    ❌     │     ❌
GET  /tasks/my            │  ❌   │    ✅     │     ❌
PATCH /tasks/{id}/accept  │  ❌   │    ✅     │     ❌
GET  /analytics/summary   │  ✅   │    ❌     │     ❌
POST /webhook/whatsapp    │  system only (Twilio sig) ❌
─────────────────────────────────────────────────
Session Rules
•	Firebase ID tokens expire every 1 hour — Flutter SDK auto-refreshes
•	On role change by admin → force token refresh immediately
•	Revoke tokens on account suspension via Firebase Auth Admin SDK
Password Policy
•	Minimum 8 chars, 1 uppercase, 1 number
•	No password reuse (last 3)
•	Admin accounts → MFA mandatory (Google Authenticator)
________________________________________
(c) Rate Limiting
python
# FastAPI middleware using slowapi

Public endpoints (unauthenticated):
  POST /webhook/whatsapp  → 30 req/min per IP

Authenticated endpoints:
  POST /needs/ocr-upload  → 10 req/min per user  (expensive API call)
  POST /dispatch/{id}     → 20 req/min per user
  All others              → 60 req/min per user

On breach → HTTP 429 response:
{
  "error": "rate_limit_exceeded",
  "retry_after_seconds": 30
}
________________________________________
(d) Input Validation & Sanitization
python
# Pydantic schemas on ALL endpoints — reject unexpected fields

class NeedManualInput(BaseModel):
    title:       str        = Field(..., min_length=3,  max_length=100)
    type:        NeedType                  # Enum: food/medical/shelter/logistics
    urgency:     int        = Field(..., ge=1, le=5)
    description: str        = Field(..., min_length=10, max_length=500)
    latitude:    float      = Field(..., ge=-90,  le=90)
    longitude:   float      = Field(..., ge=-180, le=180)

# Rules applied everywhere:
# - Strip HTML tags from all string inputs
# - Reject payloads with unexpected fields (extra="forbid")
# - Validate image MIME type server-side (not just extension)
# - Max image upload size: 10MB
________________________________________
(e) Secure API Key Handling
bash
# .env file — NEVER committed to Git

GOOGLE_VISION_API_KEY=...
GEMINI_API_KEY=...
MAPS_API_KEY=...
TWILIO_AUTH_TOKEN=...
FIREBASE_SERVICE_ACCOUNT_JSON=...

# Rules:
# ✅ All keys in environment variables via Cloud Run secrets
# ✅ Firebase client config (public keys) — safe to expose
# ❌ Service account JSON — never in frontend, never in repo
# ✅ Add .env to .gitignore before first commit (do this NOW)
# ✅ Rotate all keys after demo/submission
# ✅ Maps API key → restrict to your domain in GCP console
________________________________________
(f) OWASP Top 10 Alignment
OWASP Risk	Status	How Addressed
A01 Broken Access Control	✅	RBAC on every endpoint, ownership checks on tasks
A02 Cryptographic Failures	✅	HTTPS enforced (Cloud Run default), no plaintext PII
A03 Injection	✅	Pydantic validation, parameterized Firestore queries
A04 Insecure Design	✅	Invite-only accounts, no public self-signup
A05 Security Misconfiguration	✅	Firestore rules locked, GCP IAM least privilege
A06 Vulnerable Components	⚠️	Pin all pip dependencies, run pip audit before deploy
A07 Auth Failures	✅	Firebase Auth + MFA for admins, token revocation
A08 Integrity Failures	✅	Twilio webhook signature validation
A09 Logging Failures	⚠️	Add Cloud Logging for all auth events + dispatch actions
A10 SSRF	✅	No user-controlled URLs fetched server-side
________________________________________
(g) Firestore Security Rules
javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Users: only self-read, admin-write
    match /users/{uid} {
      allow read: if request.auth.uid == uid
                  || request.auth.token.role == "admin";
      allow write: if request.auth.token.role == "admin";
    }

    // Needs: admin full access, volunteers read-only active needs
    match /needs/{needId} {
      allow read:  if request.auth.token.role in ["admin","volunteer"];
      allow write: if request.auth.token.role == "admin";
    }

    // Tasks: admin full, volunteer only their own
    match /tasks/{taskId} {
      allow read, update: if request.auth.token.role == "admin"
                          || request.auth.uid == resource.data.volunteer_id;
      allow create: if request.auth.token.role == "admin";
    }
  }
}
________________________________________
Pre-Deployment Checklist
BEFORE PUSHING ANY CODE:
[ ] .env added to .gitignore
[ ] No API keys in frontend Flutter code
[ ] Firestore rules deployed and tested

BEFORE DEMO DAY:
[ ] All endpoints tested with wrong-role tokens (expect 403)
[ ] Rate limit tested (expect 429)
[ ] OCR prompt injection test (upload adversarial image)
[ ] MFA enabled on all admin test accounts
[ ] Maps API key domain-restricted
[ ] Run: pip audit (check vulnerable packages)
[ ] Twilio webhook signature validation confirmed
________________________________________

