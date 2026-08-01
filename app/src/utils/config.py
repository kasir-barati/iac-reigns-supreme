"""Config as a service — pydantic-settings.

Local dev reads a `.env`. Production (EC2) receives the same variables via
`docker run --env-file /etc/simple-llm-powered-app/app.env`, which is
populated from SSM Parameter Store by the systemd unit (see docs).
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

    app_env: str = Field(default="prod")
    log_level: str = Field(default="info")

    aws_region: str = Field(default="eu-central-1")
    sagemaker_endpoint_name: str = Field(default="please-set-me")
    sagemaker_model_id: str = Field(default="meta-textgeneration-llama-3-2-1b-instruct")

    llm_temperature: float = Field(default=0.2)
    llm_max_new_tokens: int = Field(default=512)

    @property
    def version(self) -> str:
        pyproject = Path(__file__).resolve().parents[2] / "pyproject.toml"
        try:
            for line in pyproject.read_text(encoding="utf-8").splitlines():
                if line.strip().startswith("version"):
                    return line.split("=", 1)[1].strip().strip('"').strip("'")
        except OSError:
            pass
        return "0.0.0"


@lru_cache
def get_settings() -> Settings:
    return Settings()
