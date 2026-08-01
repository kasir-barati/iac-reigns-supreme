SHELL := /bin/bash

.PHONY: init dev start

init:
	@if [ ! -f .env ]; then \
		cp .env.example .env; \
		echo "Created .env from .env.example"; \
	fi
	uv sync

dev:
	uv run uvicorn src.main:app --host 0.0.0.0 --port 8000 --reload

start:
	uv run uvicorn src.main:app --host 0.0.0.0 --port 8000
