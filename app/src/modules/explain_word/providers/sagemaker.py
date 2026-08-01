"""AWS SageMaker Runtime provider.

Calls :meth:`InvokeEndpoint` on the SageMaker endpoint created by Terraform.
Credentials come from the EC2 instance profile via IMDS — `boto3` picks
them up automatically. No API keys, no bearer tokens.

We intentionally do NOT use the OpenAI SDK here: SageMaker endpoints
require SigV4 signing, which `boto3` handles natively.
"""

from __future__ import annotations

import asyncio
import json
import time
from typing import Any

import boto3

from src.modules.explain_word.providers.base import LlmProvider, LlmRequest, LlmResult


class SagemakerProvider(LlmProvider):
    """LLM provider backed by a SageMaker JumpStart Llama endpoint.

    JumpStart Llama endpoints follow the HuggingFace Text Generation
    Inference (TGI) payload shape:

    Request:
        {
            "inputs": "<prompt string>",
            "parameters": {
                "temperature": 0.2,
                "max_new_tokens": 512,
                "return_full_text": false
            }
        }

    Response:
        [
            {"generated_text": "<the model's continuation>"}
        ]
    """

    name = "sagemaker"

    def __init__(self, endpoint_name: str, model_id: str, region: str) -> None:
        self._endpoint_name = endpoint_name
        self._model_id = model_id
        # `boto3.client` is thread-safe for read-only usage; we reuse one
        # client for the process lifetime.
        self._client = boto3.client("sagemaker-runtime", region_name=region)

    async def complete(self, request: LlmRequest) -> LlmResult:
        payload = {
            "inputs": request.prompt,
            "parameters": {
                "temperature": request.temperature,
                "max_new_tokens": request.max_new_tokens,
                "return_full_text": False,
                **request.extras,
            },
        }

        started = time.perf_counter()

        # boto3 is sync. Run in a threadpool to keep the event loop free.
        response = await asyncio.to_thread(
            self._client.invoke_endpoint,
            EndpointName=self._endpoint_name,
            ContentType="application/json",
            Accept="application/json",
            Body=json.dumps(payload).encode("utf-8"),
        )

        elapsed_ms = int((time.perf_counter() - started) * 1000)

        body_bytes = response["Body"].read()
        parsed: Any = json.loads(body_bytes.decode("utf-8"))

        # TGI returns [{"generated_text": "..."}]. Some JumpStart images
        # return a plain dict. Handle both.
        if isinstance(parsed, list) and parsed:
            text = str(parsed[0].get("generated_text", "")).strip()
        elif isinstance(parsed, dict):
            text = str(parsed.get("generated_text", "")).strip()
        else:
            text = ""

        return LlmResult(
            text=text,
            provider=self.name,
            model=self._model_id,
            latency_ms=elapsed_ms,
        )


__all__ = ["SagemakerProvider"]
