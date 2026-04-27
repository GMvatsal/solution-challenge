from fastapi import FastAPI, UploadFile, File
import firebase_admin
from firebase_admin import credentials, firestore
from models.need_model import NeedModel, Location
import google.cloud.vision as vision
import uuid

app = FastAPI(title="Google Solution Challenge 2026 API")

# Initialize Firebase (Requires credentials file to be set up)
try:
    cred = credentials.Certificate("path/to/serviceAccountKey_PLACEHOLDER.json")
    firebase_admin.initialize_app(cred)
    db = firestore.client()
except Exception as e:
    print(f"Warning: Firebase not initialized (missing local credentials json): {e}")
    db = None

@app.get("/")
def read_root():
    return {"message": "Welcome to the FastAPI Backend for Google Solution Challenge 2026"}

@app.get("/nearby-needs")
def get_nearby_needs():
    """
    Returns all needs where status == 'pending'.
    """
    if db:
        needs_ref = db.collection("needs")
        query = needs_ref.where("status", "==", "pending")
        docs = query.stream()
        return [doc.to_dict() for doc in docs]
    return []

@app.post("/process-report", response_model=NeedModel)
async def process_report(file: UploadFile = File(...)):
    """
    OCR Endpoint using Google Cloud Vision API.
    Receives an image, extracts text, and infers category based on keywords.
    """
    content = await file.read()
    full_text = ""
    
    # Process image with Vision API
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
        location=Location(lat=37.422, lng=-122.084), # Simulated location
        status="pending"
    )
    
    # Save the data to Firestore in the 'needs' collection
    if db:
        # We use model_dump() for pydantic v2 compatibility
        db.collection("needs").document(need_data.id).set(need_data.model_dump())
        
    return need_data

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
