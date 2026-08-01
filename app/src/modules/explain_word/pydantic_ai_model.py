"""PydanticAI custom :class:`Model` backed by our :class:`LlmProvider`.

PydanticAI ships adapters for OpenAI, Anthropic, Groq, etc. SageMaker is
not one of them, so we implement the minimal :class:`Model` interface and
delegate to our provider abstraction.

Only text-in / text-out chat is supported — enough for the explain-word
mutation.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import datetime, timezone
from typing import Any

from pydantic_ai.messages import (
    ModelMessage,
    ModelRequest,
    ModelResponse,
    TextPart,
    UserPromptPart,
)
from pydantic_ai.models import Model, ModelRequestParameters
from pydantic_ai.settings import ModelSettings
from pydantic_ai.usage import RequestUsage

from src.modules.explain_word.providers.base import LlmProvider, LlmRequest


def _messages_to_prompt(messages: list[ModelMessage]) -> str:
    """Flatten PydanticAI's structured messages into a plain string.

    Llama-3.2-instruct is fine with a lightly-formatted prompt; we tag
    system vs user turns so the model has some structure to lean on.
    """
    parts: list[str] = []
    for message in messages:
        if isinstance(message, ModelRequest):
            for part in message.parts:
                if isinstance(part, UserPromptPart):
                    parts.append(f"### User\n{part.content}")
                else:
                    # System prompts, tool returns, etc. — treat as system context.
                    content = getattr(part, "content", None)
                    if content:
                        parts.append(f"### System\n{content}")
        elif isinstance(message, ModelResponse):
            for part in message.parts:
                if isinstance(part, TextPart):
                    parts.append(f"### Assistant\n{part.content}")
    parts.append("### Assistant\n")
    return "\n\n".join(parts)


@dataclass
class SagemakerModel(Model):
    """PydanticAI adapter around :class:`LlmProvider`.

    Attributes:
        llm_provider: The underlying provider that actually talks to SageMaker.
            (Named ``llm_provider`` — not ``provider`` — because
            :class:`pydantic_ai.models.Model` reserves ``provider`` as a
            read-only property.)
        default_temperature: Sampling temperature used when the caller does
            not supply one via :class:`ModelSettings`.
        default_max_new_tokens: Same, for output length.
    """

    llm_provider: LlmProvider
    default_temperature: float = 0.2
    default_max_new_tokens: int = 512

    @property
    def model_name(self) -> str:
        return "sagemaker"

    @property
    def system(self) -> str:
        return "sagemaker"

    async def request(
        self,
        messages: list[ModelMessage],
        model_settings: ModelSettings | None,
        model_request_parameters: ModelRequestParameters,
    ) -> ModelResponse:
        prompt = _messages_to_prompt(messages)
        settings: dict[str, Any] = dict(model_settings or {})

        req = LlmRequest(
            prompt=prompt,
            temperature=float(settings.get("temperature", self.default_temperature)),
            max_new_tokens=int(settings.get("max_tokens", self.default_max_new_tokens)),
        )

        result = await self.llm_provider.complete(req)

        return ModelResponse(
            parts=[TextPart(content=result.text)],
            model_name=result.model,
            timestamp=datetime.now(tz=timezone.utc),
            usage=RequestUsage(),  # SageMaker InvokeEndpoint does not return token counts.
        )


__all__ = ["SagemakerModel"]
