"""Shared Groq Chat Completions helper for backend LLM calls."""

from __future__ import annotations

import logging
import os

import httpx

logger = logging.getLogger(__name__)


def groq_chat(prompt: str, *, max_tokens: int = 400, temperature: float = 0.2) -> str | None:
    """Call Groq chat completions if GROQ_API_KEY is set; returns text or None."""
    api_key = os.getenv("GROQ_API_KEY", "").strip()
    if not api_key:
        return None

    model = os.getenv("GROQ_MODEL", "openai/gpt-oss-120b")
    try:
        with httpx.Client(timeout=20.0) as client:
            resp = client.post(
                "https://api.groq.com/openai/v1/chat/completions",
                headers={
                    "Authorization": f"Bearer {api_key}",
                    "Content-Type": "application/json",
                },
                json={
                    "model": model,
                    "messages": [{"role": "user", "content": prompt}],
                    "temperature": temperature,
                    "max_tokens": max_tokens,
                },
            )
            resp.raise_for_status()
            choices = resp.json().get("choices") or []
            if choices:
                text = (choices[0].get("message") or {}).get("content", "").strip()
                return text or None
    except Exception as exc:
        logger.warning("Groq chat (%s) failed: %s", model, exc)
    return None
