"""Provider-agnostic LLM contract.

Every concrete provider (SagemakerProvider, potentially more later)
implements :class:`LlmProvider`. The rest of the code depends on this
abstraction, not on `boto3` / SageMaker specifics.

Mirrors the shape of `qwen-tts-playground/src/modules/synthesize/providers/base.py`.
"""

from __future__ import annotations

from abc import ABC, abstractmethod
from dataclasses import dataclass, field
from typing import Any


@dataclass(frozen=True)
class LlmRequest:
    """Logical, provider-neutral request."""

    prompt: str
    temperature: float = 0.2
    max_new_tokens: int = 512
    extras: dict[str, Any] = field(default_factory=dict)


@dataclass(frozen=True)
class LlmResult:
    """Result of a completion call."""

    text: str
    provider: str
    model: str
    latency_ms: int


@dataclass(frozen=True)
class HealthStatus:
    ok: bool
    detail: str | None = None


class LlmProvider(ABC):
    """Abstract LLM provider. Everything is async."""

    name: str

    @abstractmethod
    async def complete(self, request: LlmRequest) -> LlmResult:
        """Run a completion. Raises on transport / decoding errors."""

    async def health(self) -> HealthStatus:
        """Default probe: cheap 1-token completion.

        Providers with a cheaper liveness signal should override.
        """

        try:
            await self.complete(LlmRequest(prompt="ping", max_new_tokens=1))
        except Exception as exc:  # noqa: BLE001
            return HealthStatus(ok=False, detail=f"{type(exc).__name__}: {exc}")
        return HealthStatus(ok=True)


__all__ = ["HealthStatus", "LlmProvider", "LlmRequest", "LlmResult"]
