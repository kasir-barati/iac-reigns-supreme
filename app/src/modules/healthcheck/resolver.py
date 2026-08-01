"""Trivial healthcheck query — hardcoded so it always answers."""

from __future__ import annotations

import strawberry


@strawberry.type
class HealthcheckStatus:
    status: str


def healthcheck() -> HealthcheckStatus:
    return HealthcheckStatus(status="running")
