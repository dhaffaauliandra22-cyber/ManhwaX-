from pydantic import AnyHttpUrl, BaseModel, ConfigDict, Field, field_validator


class GoogleLoginRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")

    id_token: str = Field(min_length=100, max_length=8192)


class UserSummary(BaseModel):
    id: str
    email: str
    display_name: str
    avatar_url: str | None


class AuthSession(BaseModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int
    user: UserSummary


class ProgressWrite(BaseModel):
    model_config = ConfigDict(extra="forbid")

    manga_id: str = Field(min_length=1, max_length=64)
    manga_title: str = Field(default="", max_length=500)
    cover_url: AnyHttpUrl | None = None
    chapter_number: str | None = Field(default=None, max_length=40)
    page_index: int = Field(default=0, ge=0, le=100_000)
    scroll_offset: float = Field(default=0, ge=0, le=100_000_000)

    @field_validator("cover_url")
    @classmethod
    def cover_url_must_use_https(cls, value: AnyHttpUrl | None) -> AnyHttpUrl | None:
        if value is not None and value.scheme != "https":
            raise ValueError("Cover URLs must use HTTPS.")
        return value


class BookmarkWrite(BaseModel):
    model_config = ConfigDict(extra="forbid")

    manga_title: str = Field(min_length=1, max_length=500)
    cover_url: AnyHttpUrl | None = None

    @field_validator("cover_url")
    @classmethod
    def cover_url_must_use_https(cls, value: AnyHttpUrl | None) -> AnyHttpUrl | None:
        if value is not None and value.scheme != "https":
            raise ValueError("Cover URLs must use HTTPS.")
        return value


class ProgressEntry(BaseModel):
    id: str
    manga_id: str
    manga_title: str
    cover_url: str | None
    chapter_id: str
    chapter_number: str | None
    page_index: int
    scroll_offset: float
    updated_at: str


class BookmarkEntry(BaseModel):
    manga_id: str
    manga_title: str
    cover_url: str | None
    created_at: str
