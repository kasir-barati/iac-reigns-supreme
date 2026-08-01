"""GraphQL resolver for the `explainWord` mutation."""

from __future__ import annotations

import logging
from typing import Annotated

import strawberry
from pydantic import StringConstraints

from src.modules.explain_word.agent import explain_word_via_agent
from src.modules.explain_word.types import WordExplanationType


_logger = logging.getLogger(__name__)


async def explain_word(
    word: Annotated[
        str,
        StringConstraints(strip_whitespace=True, min_length=1, max_length=64),
        strawberry.argument(description="The single word to explain."),
    ],
    context: Annotated[
        str,
        StringConstraints(strip_whitespace=True, min_length=1, max_length=2000),
        strawberry.argument(
            description="The sentence/paragraph the word appears in. Used for disambiguation.",
        ),
    ],
) -> WordExplanationType:
    try:
        result = await explain_word_via_agent(word=word, context=context)
    except Exception:
        _logger.exception("explain_word failed", extra={"word": word})
        raise
    return WordExplanationType.from_pydantic(result)
