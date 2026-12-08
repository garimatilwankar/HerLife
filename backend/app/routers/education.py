from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.database import get_db
from app.learn_content import ARTICLES
from app.models.education import EducationArticle
from app.schemas.education import EducationResponse

router = APIRouter(
    prefix="/api/education",
    tags=["Education"],
)


_is_seeded = False


def seed_education_data(db: Session):
    """Makes the education table match app/learn_content.py.

    Runs once per server start. New titles are added, changed articles
    are updated, and rows whose title is no longer in the list (or
    duplicate titles) are deleted. To add or edit an article, change
    learn_content.py and restart uvicorn.
    """
    global _is_seeded
    if _is_seeded:
        return

    wanted = {article["title"]: article for article in ARTICLES}
    rows = db.scalars(
        select(EducationArticle).order_by(EducationArticle.id.asc())
    ).all()

    kept: set[str] = set()
    for row in rows:
        data = wanted.get(row.title)
        if data is None or row.title in kept:
            db.delete(row)
            continue

        kept.add(row.title)
        for field, value in data.items():
            if getattr(row, field) != value:
                setattr(row, field, value)

    for title, data in wanted.items():
        if title not in kept:
            db.add(EducationArticle(**data))

    db.commit()
    _is_seeded = True


@router.get("", response_model=list[EducationResponse])
def get_education_articles(
    lifecycle_stage: str | None = Query(None),
    category: str | None = Query(None),
    db: Session = Depends(get_db),
):
    seed_education_data(db)

    query = select(EducationArticle)

    if lifecycle_stage:
        # Match the user's stage or general articles (no stage set)
        query = query.where(
            (EducationArticle.lifecycle_stage == lifecycle_stage)
            | (EducationArticle.lifecycle_stage.is_(None))
        )

    if category and category.strip().lower() != "all":
        query = query.where(EducationArticle.category == category.strip())

    query = query.order_by(EducationArticle.id.asc())

    return list(db.scalars(query).all())


@router.get("/{content_id}", response_model=EducationResponse)
def get_education_article(
    content_id: int,
    db: Session = Depends(get_db),
):
    seed_education_data(db)

    article = db.scalar(
        select(EducationArticle).where(EducationArticle.id == content_id)
    )

    if article is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Educational content not found.",
        )

    return article