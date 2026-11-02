
from datetime import date
from typing import Annotated

from fastapi import FastAPI
from pydantic import (
    BaseModel,
    Field,
    StringConstraints,
    field_validator
)

from planner import create_event_plan

app = FastAPI()


class EventRequest(BaseModel):
    event_type: Annotated[
        str,
        StringConstraints(strip_whitespace=True, min_length=1)
    ]

    budget: int = Field(gt=0)

    guest_count: int = Field(gt=0)

    location: Annotated[
        str,
        StringConstraints(strip_whitespace=True, min_length=1)
    ]

    event_date: date

    preferences: list[
        Annotated[str, StringConstraints(strip_whitespace=True, min_length=1)]
    ] = Field(default_factory=list)

    @field_validator("event_date")
    @classmethod
    def validate_event_date(cls, value):
        if value < date.today():
            raise ValueError("Event date cannot be in the past")
        return value


@app.get("/")
def home():
    return {"message": "Welcome to OmniEvent API"}


@app.post("/events/plan")
def plan_event(event: EventRequest):

    plan = create_event_plan(
        event.event_type,
        event.budget,
        event.guest_count,
        event.location,
        event.event_date,
        event.preferences
    )

    return {
        "message": "Event plan generated successfully",
        "plan": plan
    }
