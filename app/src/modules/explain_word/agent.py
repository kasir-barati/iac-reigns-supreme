"""PydanticAI agent that produces a :class:`WordExplanation`.

The agent is built once at module import so we don't recreate the HTTP
client on every request.
"""

from __future__ import annotations

from pathlib import Path

from jinja2 import Template
from pydantic_ai import Agent
from pydantic_ai.output import NativeOutput

from src.modules.explain_word.providers.registry import resolve_provider
from src.modules.explain_word.pydantic_ai_model import SagemakerModel
from src.modules.explain_word.types import WordExplanation
from src.utils import get_settings


_PROMPTS_DIR = Path(__file__).resolve().parent / "prompts"
PROMPT_VERSION = "v1"


def _load_prompt(word: str, context: str) -> str:
    template_path = _PROMPTS_DIR / f"{PROMPT_VERSION}.j2"
    template = Template(template_path.read_text(encoding="utf-8"))
    return template.render(word=word, context=context)


def _build_agent() -> Agent[None, WordExplanation]:
    settings = get_settings()
    provider = resolve_provider(settings)
    model = SagemakerModel(
        llm_provider=provider,
        default_temperature=settings.llm_temperature,
        default_max_new_tokens=settings.llm_max_new_tokens,
    )
    return Agent(
        model,
        name="explain_word",
        output_type=NativeOutput(WordExplanation),
    )


_AGENT: Agent[None, WordExplanation] = _build_agent()


async def explain_word_via_agent(word: str, context: str) -> WordExplanation:
    prompt = _load_prompt(word=word, context=context)
    result = await _AGENT.run(prompt)
    return result.output


__all__ = ["explain_word_via_agent"]
