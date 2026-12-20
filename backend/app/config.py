from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Конфигурация интеграции API ↔ PostgreSQL."""

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_name: str = "Equipment Accounting API"
    database_url: str = (
        "postgresql+psycopg://equipment:equipment_secret@127.0.0.1:5433/equipment_db"
    )
    cors_origins: list[str] = [
        "http://localhost:8080",
        "http://127.0.0.1:8080",
        "http://localhost:3000",
        "http://127.0.0.1:3000",
    ]


settings = Settings()
