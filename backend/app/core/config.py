from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")

    app_name: str = "MangaReader API"
    cors_origins: list[str] = ["http://localhost"]
    rate_limit_requests: int = 120
    rate_limit_window_seconds: int = 60
    database_url: str = "sqlite:///./mangareader.db"
    google_client_ids: str = ""
    jwt_secret: str = ""
    jwt_issuer: str = "mangareader-api"
    access_token_expire_minutes: int = 10080

    @property
    def google_audiences(self) -> tuple[str, ...]:
        return tuple(
            client_id.strip()
            for client_id in self.google_client_ids.split(",")
            if client_id.strip()
        )


@lru_cache
def get_settings() -> Settings:
    return Settings()
