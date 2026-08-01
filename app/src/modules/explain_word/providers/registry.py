"""Provider factory. Config drives which concrete provider is returned."""

from __future__ import annotations

from functools import lru_cache

from src.modules.explain_word.providers.base import LlmProvider
from src.modules.explain_word.providers.sagemaker import SagemakerProvider
from src.utils import Settings, get_settings


@lru_cache
def _cached_provider(endpoint: str, model_id: str, region: str) -> LlmProvider:
    return SagemakerProvider(endpoint_name=endpoint, model_id=model_id, region=region)


def resolve_provider(settings: Settings | None = None) -> LlmProvider:
    """Return the configured provider.

    Currently only SageMaker is supported. Adding a new provider means
    dispatching on a `settings.llm_provider` field.
    """
    s = settings or get_settings()
    return _cached_provider(
        endpoint=s.sagemaker_endpoint_name,
        model_id=s.sagemaker_model_id,
        region=s.aws_region,
    )


__all__ = ["resolve_provider"]
