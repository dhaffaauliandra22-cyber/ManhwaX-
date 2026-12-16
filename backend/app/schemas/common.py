from pydantic import BaseModel


class Meta(BaseModel):
    page: int = 1
    per_page: int = 24
    total: int = 0
    has_next: bool = False


class ErrorDetail(BaseModel):
    code: str
    message: str
    retry_after_seconds: int | None = None


class Envelope[T](BaseModel):
    success: bool
    data: T | None = None
    meta: Meta | None = None
    error: ErrorDetail | None = None
