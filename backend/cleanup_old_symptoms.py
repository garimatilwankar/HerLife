"""One-off. From the backend folder, with the venv active:

    python cleanup_old_symptoms.py

Lists Cramps rows from before today, then asks before deleting them.
"""
from datetime import date

from sqlalchemy import text

from app.database import engine

with engine.begin() as conn:
    rows = conn.execute(
        text(
            "SELECT id, name, recorded_on FROM symptoms "
            "WHERE name = 'Cramps' AND recorded_on < :today "
            "ORDER BY recorded_on"
        ),
        {"today": date.today()},
    ).fetchall()

    for row in rows:
        print(row)
    print(f"{len(rows)} old Cramps rows found.")

    if rows and input("Delete them? (y/n) ").strip().lower() == "y":
        conn.execute(
            text(
                "DELETE FROM symptoms "
                "WHERE name = 'Cramps' AND recorded_on < :today"
            ),
            {"today": date.today()},
        )
        print("Deleted.")