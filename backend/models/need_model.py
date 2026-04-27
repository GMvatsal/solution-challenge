from pydantic import BaseModel

class Location(BaseModel):
    lat: float
    lng: float

class NeedModel(BaseModel):
    id: str
    category: str
    urgency: int
    location: Location
    status: str
