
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


def create_event_plan(
    event_type, budget, guest_count,
    location, event_date, preferences
):

    event_key = event_type.strip().lower()

    # Select event-specific budget rules
    percentages = EVENT_BUDGET_RULES.get(
        event_key,
        {
            "venue": 0.40,
            "catering": 0.30,
            "decoration": 0.20,
            "photography": 0.10
        }
    )

    # Guest count adjustment
    if guest_count <= 100:
        guest_multiplier = 0.9
    elif guest_count <= 300:
        guest_multiplier = 1.0
    elif guest_count <= 500:
        guest_multiplier = 1.1
    else:
        guest_multiplier = 1.2

    adjusted_weights = percentages.copy()

    adjusted_weights["venue"] *= guest_multiplier
    adjusted_weights["catering"] *= guest_multiplier

    # Preferences adjustment
    preference_multipliers = {
        "quality food": "catering",
        "elegant decoration": "decoration",
        "indoor venue": "venue"
    }

    for preference in preferences:
        preference_key = preference.strip().lower()

        category = preference_multipliers.get(preference_key)

        if category:
            adjusted_weights[category] *= 1.10

    # Normalize budget weights
    total_weight = sum(adjusted_weights.values())

    percentages = {
        category: weight / total_weight
        for category, weight in adjusted_weights.items()
    }

    # Calculate budget breakdown
    budget_breakdown = {
        category: round(budget * percentage)
        for category, percentage in percentages.items()
    }

    # Correct rounding difference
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
        "planning_status": "Preference-based event plan created"
    }
