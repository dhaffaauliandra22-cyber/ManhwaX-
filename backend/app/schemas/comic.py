from pydantic import BaseModel, ConfigDict, Field, HttpUrl


class ChapterSummary(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str
    comic_id: str
    number: float = Field(ge=0)
    title: str
    published_at: str | None = None


class Comic(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str
    title: str
    cover_url: HttpUrl | None = None
    synopsis: str = ""
    status: str = "ongoing"
    rating: float | None = Field(default=None, ge=0, le=10)
    view_count: int = Field(default=0, ge=0)
    genres: list[str] = Field(default_factory=list)
    updated_at: str | None = None


class Chapter(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id: str
    comic_id: str
    number: float = Field(ge=0)
    title: str
    page_urls: list[HttpUrl] = Field(default_factory=list)
