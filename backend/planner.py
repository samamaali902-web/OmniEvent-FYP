
EVENT_BUDGET_RULES = {
    "wedding": {
        "venue": 0.35,
        "catering": 0.35,
        "decoration": 0.20,
        "photography": 0.10
    },
    "birthday": {
        "venue": 0.20,
        "catering": 0.25,
        "decoration": 0.35,
        "photography": 0.20
    },
    "conference": {
        "venue": 0.40,
        "catering": 0.30,
        "decoration": 0.10,
        "photography": 0.20
    }
}


def create_event_plan(event_type, budget, guest_count, location, event_date, preferences):

    event_key = event_type.strip().lower()

    # Select budget rules according to event type
    percentages = EVENT_BUDGET_RULES.get(
        event_key,
        {
            "venue": 0.40,
            "catering": 0.30,
            "decoration": 0.20,
            "photography": 0.10
        }
    )

    # Calculate category-wise budget
    budget_breakdown = {
        category: round(budget * percentage)
        for category, percentage in percentages.items()
    }

    # Correct any rounding difference so total equals the given budget
    difference = budget - sum(budget_breakdown.values())
    budget_breakdown["photography"] += difference

    return {
        "event_type": event_type,
        "budget": budget,
        "guest_count": guest_count,
        "location": location,
        "event_date": event_date,
        "preferences": preferences,
        "budget_breakdown": budget_breakdown,
        "planning_status": "Event-specific basic plan created"
    }
