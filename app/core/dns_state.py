"""Shared DNS state for testing.

This module provides a shared state that both BDD Given steps and API endpoints
can access. In production, DNS propagation and provider detection would use real
DNS resolver queries.
"""

# DNS propagation rates keyed by domain name
_propagation: dict[str, dict[str, int]] = {}

# DNS provider hints keyed by domain name
_providers: dict[str, str] = {}


def set_propagation(domain: str, a_pct: int, cname_pct: int) -> None:
    _propagation[domain] = {"a": a_pct, "cname": cname_pct}


def get_propagation(domain: str) -> tuple[int, int]:
    data = _propagation.get(domain, {"a": 80, "cname": 60})
    return data["a"], data["cname"]


def set_provider(domain: str, provider: str) -> None:
    _providers[domain] = provider


def get_provider(domain: str) -> str:
    return _providers.get(domain, "Unknown")


def clear() -> None:
    _propagation.clear()
    _providers.clear()
