from fastapi import APIRouter, Depends, HTTPException, Response, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy import delete, select
from sqlalchemy.orm import Session

from app.core.security import (
    create_access_token,
    get_current_user,
    hash_password,
    verify_password,
)
from app.database import Base, get_db
from app.models.user import User
from app.schemas.auth import (
    RegisterRequest,
    TokenResponse,
    UserResponse,
)

router = APIRouter(
    prefix="/api/auth",
    tags=["Authentication"],
)


@router.post(
    "/register",
    response_model=UserResponse,
    status_code=status.HTTP_201_CREATED,
)
def register(
    data: RegisterRequest,
    db: Session = Depends(get_db),
):
    clean_email = data.email.strip().lower()
    existing_user = db.scalar(
        select(User).where(
            User.email == clean_email
        )
    )

    if existing_user:
        raise HTTPException(
            status_code=400,
            detail="An account with this email already exists.",
        )

    user = User(
        name=data.name.strip(),
        email=clean_email,
        password_hash=hash_password(data.password),
    )

    db.add(user)
    db.commit()
    db.refresh(user)

    return user


@router.post(
    "/login",
    response_model=TokenResponse,
)
def login(
    form_data: OAuth2PasswordRequestForm = Depends(),
    db: Session = Depends(get_db),
):
    clean_username = form_data.username.strip().lower()
    user = db.scalar(
        select(User).where(
            User.email == clean_username
        )
    )

    if not user or not verify_password(
        form_data.password,
        user.password_hash,
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Email or password is incorrect.",
        )

    token = create_access_token(user.id)

    return {
        "access_token": token,
        "token_type": "bearer",
    }


@router.get(
    "/me",
    response_model=UserResponse,
)
def get_me(
    current_user: User = Depends(get_current_user),
):
    return current_user


@router.delete(
    "/me",
    status_code=status.HTTP_204_NO_CONTENT,
)
def delete_me(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Deletes the logged-in user and every row that belongs to them.

    Any table with a user_id column is cleared for this user, so new
    tables (check-ins, periods, symptoms, profile, chats) are covered
    without editing this function. Tables are cleared in reverse
    dependency order so foreign keys never block the delete.
    """
    user_id = current_user.id
    users_table = User.__table__

    try:
        for table in reversed(Base.metadata.sorted_tables):
            if table is users_table or "user_id" not in table.c:
                continue
            db.execute(delete(table).where(table.c.user_id == user_id))

        db.execute(delete(users_table).where(users_table.c.id == user_id))
        db.commit()
    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Could not delete the account. Please try again.",
        )

    return Response(status_code=status.HTTP_204_NO_CONTENT)