from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import firebase_admin
from firebase_admin import credentials, firestore
from models.need_model import NeedModel, Location
import google.cloud.vision as vision
import uuid
import math

app = FastAPI(title="Google Solution Challenge 2026 API")

# ── CORS ────────────────────────────────────────────────────────────────────
# Fix #1: Without this, Flutter Web gets a blank screen because the browser
# blocks cross-origin requests to the FastAPI server.
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],   # Tighten to your domain before production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ── Firebase ─────────────────────────────────────────────────────────────────
# Fix #2: Use the actual key file (my-key.json) that lives in the backend/
# folder, instead of the placeholder path that caused silent init failures.
try:
    cred = credentials.Certificate("my-key.json")
    firebase_admin.initialize_app(cred)
    db = firestore.client()
except Exception as e:
    print(f"Warning: Firebase not initialised (missing my-key.json): {e}")
    db = None


# ── Root ─────────────────────────────────────────────────────────────────────

@app.get("/")
def read_root():
    return {"message": "Welcome to the FastAPI Backend for Google Solution Challenge 2026"}


# ── Nearby needs ──────────────────────────────────────────────────────────────

@app.get("/nearby-needs")
def get_nearby_needs():
    """Returns all needs where status == 'pending'."""
    if db:
        docs = db.collection("needs").where("status", "==", "pending").stream()
        return [doc.to_dict() for doc in docs]
    return []


# ── OCR ingestion ─────────────────────────────────────────────────────────────

@app.post("/process-report", response_model=NeedModel)
async def process_report(file: UploadFile = File(...)):
    """
    OCR Endpoint using Google Cloud Vision API.
    Receives an image, extracts text, and infers category based on keywords.
    Fix #3: python-multipart must be installed for UploadFile to work.
    """
    content = await file.read()
    full_text = ""

    try:
        client = vision.ImageAnnotatorClient()
        image = vision.Image(content=content)
        response = client.text_detection(image=image)
        texts = response.text_annotations

        if texts:
            full_text = texts[0].description

        if response.error.message:
            print(f"Vision API Error: {response.error.message}")
    except Exception as e:
        print(f"Error processing image with Vision API: {e}")

    full_text_lower = full_text.lower()
    category = "Other"
    urgency = 3

    if any(word in full_text_lower for word in ["water", "hungry", "food"]):
        category = "Food"
        urgency = 4
    elif any(word in full_text_lower for word in ["help", "injury"]):
        category = "Medical"
        urgency = 5

    need_data = NeedModel(
        id=str(uuid.uuid4()),
        category=category,
        urgency=urgency,
        location=Location(lat=37.422, lng=-122.084),
        status="pending",
    )

    if db:
        db.collection("needs").document(need_data.id).set(need_data.model_dump())

    return need_data


# ── Volunteer matching ────────────────────────────────────────────────────────

def _haversine_km(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    """Returns the great-circle distance in kilometres between two coordinates."""
    R = 6371.0
    phi1, phi2 = math.radians(lat1), math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dlambda = math.radians(lng2 - lng1)
    a = math.sin(dphi / 2) ** 2 + math.cos(phi1) * math.cos(phi2) * math.sin(dlambda / 2) ** 2
    return R * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))


def _skill_for_category(category: str) -> str:
    """Maps a need category to the volunteer skill that satisfies it."""
    return {
        "Food": "food",
        "Medical": "medical",
        "Shelter": "logistics",
        "Logistics": "logistics",
    }.get(category, "")


@app.get("/match/{need_id}")
def match_volunteers(need_id: str):
    """
    Fix #4: Implements the volunteer scoring formula from the PRD:
        score = (1 / distance_km) * 0.50
              + skill_match        * 0.35
              + has_vehicle        * 0.15
    Returns the top-5 available volunteers sorted by score (desc).
    """
    if not db:
        raise HTTPException(status_code=503, detail="Database not available")

    # Fetch the need
    need_doc = db.collection("needs").document(need_id).get()
    if not need_doc.exists:
        raise HTTPException(status_code=404, detail="Need not found")

    need = need_doc.to_dict()
    need_lat = need["location"]["lat"]
    need_lng = need["location"]["lng"]
    required_skill = _skill_for_category(need.get("category", ""))

    # Fetch all available volunteers
    volunteers = db.collection("users").where("is_available", "==", True).stream()

    scored = []
    for vol_doc in volunteers:
        v = vol_doc.to_dict()
        loc = v.get("location")
        if not loc:
            continue

        distance_km = _haversine_km(need_lat, need_lng, loc["lat"], loc["lng"])
        # Avoid division by zero if volunteer is at exact same location
        proximity = 1 / max(distance_km, 0.1)

        skill_match = 1.0 if required_skill in v.get("skills", []) else 0.0
        has_vehicle = 1.0 if v.get("has_vehicle", False) else 0.0

        score = proximity * 0.50 + skill_match * 0.35 + has_vehicle * 0.15

        scored.append({
            "uid": vol_doc.id,
            "name": v.get("name", ""),
            "distance_km": round(distance_km, 2),
            "score": round(score, 4),
            "skills": v.get("skills", []),
            "has_vehicle": v.get("has_vehicle", False),
        })

    # Return top 5 by score descending
    top5 = sorted(scored, key=lambda x: x["score"], reverse=True)[:5]
    return {"need_id": need_id, "matches": top5}


# ── Entrypoint ────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
