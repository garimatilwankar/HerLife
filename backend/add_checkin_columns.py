"""Run once, from the backend folder with the venv active:

    python add_checkin_columns.py

Adds sleep_quality and water_glasses to daily_checkins. Safe to run twice.
If the import below fails, copy the engine import from add_profile_columns.py.
"""
from sqlalchemy import text

from app.database import engine

COLUMNS = [
    "sleep_quality INTEGER",
    "water_glasses INTEGER",
]

with engine.begin() as conn:
    for column in COLUMNS:
        conn.execute(
            text(f"ALTER TABLE daily_checkins ADD COLUMN IF NOT EXISTS {column}")
        )

print("daily_checkins updated.")