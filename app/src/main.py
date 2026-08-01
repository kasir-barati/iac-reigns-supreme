"""FastAPI + Strawberry GraphQL entrypoint.

Exposes:
  - `/graphql` — GraphQL endpoint with GraphiQL enabled.
  - `/health`  — cheap HTTP health check for load balancers / smoke tests.
"""

from __future__ import annotations

from fastapi import FastAPI
from strawberry.fastapi import GraphQLRouter

from src.schema import schema
from src.utils import get_settings


app = FastAPI(
    title="simple-llm-powered-app",
    description="PydanticAI + AWS SageMaker JumpStart Llama-3.2-1B behind a Strawberry GraphQL API.",
    version=get_settings().version,
)

graphql_app: GraphQLRouter = GraphQLRouter(schema, graphql_ide="graphiql")
app.include_router(graphql_app, prefix="/graphql")


@app.get("/health", tags=["ops"])
def http_health() -> dict[str, str]:
    return {"status": "ok", "version": get_settings().version}
