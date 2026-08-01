"""Strawberry schema — one query, one mutation.

- Query `healthcheck` returns a hardcoded `{ status: "running" }`.
- Mutation `explainWord(word, context)` calls the PydanticAI agent.
"""

from __future__ import annotations

import strawberry

from src.modules.explain_word.resolver import explain_word
from src.modules.explain_word.types import WordExplanationType
from src.modules.healthcheck.resolver import HealthcheckStatus, healthcheck


@strawberry.type
class Query:
    healthcheck: HealthcheckStatus = strawberry.field(resolver=healthcheck)


@strawberry.type
class Mutation:
    explain_word: WordExplanationType = strawberry.mutation(resolver=explain_word)


schema = strawberry.Schema(query=Query, mutation=Mutation)
