"""Configuration exposed as a first-class dependency.

Values come from environment variables (12-factor style). In local dev the
Makefile writes a `.env` file. In production the EC2 instance's systemd
unit passes env vars via `docker run -e ...` (populated from SSM Parameter
Store by the deploy workflow) — the app itself does not read `.env`.
"""

from functools import lru_cache
from pathlib import Path

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_name: str = Field(default="dockerized-rest-api-in-python")
    app_env: str = Field(default="prod")
    log_level: str = Field(default="info")

    @property
    def version(self) -> str:
        """Read the version from pyproject.toml at runtime.

        `pyproject.toml` is copied into the runtime image (see Dockerfile).
        """
        pyproject = Path(__file__).resolve().parents[2] / "pyproject.toml"
        try:
            for line in pyproject.read_text(encoding="utf-8").splitlines():
                if line.strip().startswith("version"):
                    # e.g. `version = "1.2.3"` → "1.2.3"
                    return line.split("=", 1)[1].strip().strip('"').strip("'")
        except OSError:
            pass
        return "0.0.0"


@lru_cache
def get_settings() -> Settings:
    return Settings()
