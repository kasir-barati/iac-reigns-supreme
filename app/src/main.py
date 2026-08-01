"""FastAPI entrypoint. Exposes a health check and a trivial /items resource
so Swagger UI has something to play with."""

from typing import Annotated

from fastapi import Depends, FastAPI, HTTPException, status
from pydantic import BaseModel, Field

from src.config import Settings, get_settings


class Health(BaseModel):
    status: str
    version: str
    env: str


class Item(BaseModel):
    id: int
    name: str = Field(min_length=1, max_length=64)


DUMMY_ITEMS: dict[int, Item] = {
    1: Item(id=1, name="alpha"),
    2: Item(id=2, name="beta"),
    3: Item(id=3, name="gamma"),
}


app = FastAPI(
    title="dockerized-rest-api-in-python",
    description="Tiny FastAPI demo deployed to plain EC2 via Docker.",
    version=get_settings().version,
    docs_url="/docs",
    redoc_url="/redoc",
)


@app.get("/health", response_model=Health, tags=["ops"])
def health(settings: Annotated[Settings, Depends(get_settings)]) -> Health:
    return Health(status="ok", version=settings.version, env=settings.app_env)


@app.get("/items", response_model=list[Item], tags=["items"])
def list_items() -> list[Item]:
    return list(DUMMY_ITEMS.values())


@app.get("/items/{item_id}", response_model=Item, tags=["items"])
def get_item(item_id: int) -> Item:
    item = DUMMY_ITEMS.get(item_id)
    if item is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="item not found")
    return item
