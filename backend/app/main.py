from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from app.api.v1.account_routes import account_router
from app.api.v1.account_routes import router as auth_router
from app.api.v1.routes import router
from app.core.config import get_settings
from app.core.database import initialize_database
from app.schemas.common import Envelope, ErrorDetail

settings = get_settings()


@asynccontextmanager
async def lifespan(_: FastAPI):
    initialize_database()
    yield


app = FastAPI(title=settings.app_name, version="1.0.0", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=False,
    allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type", "If-None-Match"],
)
app.include_router(router)
app.include_router(auth_router)
app.include_router(account_router)


@app.get("/readyz")
async def readyz() -> dict[str, str]:
    return {"status": "ready"}


@app.get("/healthz")
async def healthz() -> dict[str, str]:
    return {"status": "ok"}


@app.exception_handler(HTTPException)
async def http_exception_handler(
    _: Request,
    exception: HTTPException,
) -> JSONResponse:
    status_code = exception.status_code
    code = {
        401: "UNAUTHORIZED",
        404: "NOT_FOUND",
        422: "VALIDATION_ERROR",
        429: "RATE_LIMITED",
    }.get(status_code, "REQUEST_FAILED")
    message = (
        exception.detail
        if isinstance(exception.detail, str)
        else "The request could not be completed."
    )
    body = Envelope[None](
        success=False,
        error=ErrorDetail(code=code, message=message),
    )
    headers = exception.headers or {}
    return JSONResponse(
        status_code=status_code,
        content=body.model_dump(mode="json", exclude_none=True),
        headers=headers,
    )


@app.exception_handler(RequestValidationError)
async def validation_exception_handler(
    _: Request,
    exception: RequestValidationError,
) -> JSONResponse:
    del exception
    body = Envelope[None](
        success=False,
        error=ErrorDetail(
            code="VALIDATION_ERROR",
            message="The request payload is invalid.",
        ),
    )
    return JSONResponse(
        status_code=422,
        content=body.model_dump(mode="json", exclude_none=True),
    )
