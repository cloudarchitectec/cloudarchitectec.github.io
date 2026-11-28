"""Approved tag list and retired synonyms (data/tags.yaml)."""

from __future__ import annotations

from pathlib import Path

import yaml

REPO_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_REGISTRY_PATH = REPO_ROOT / "data" / "tags.yaml"


def load_registry(path: Path | None = None) -> tuple[set[str], dict[str, str]]:
    """Return (approved tags, synonym -> approved tag)."""
    registry = path or DEFAULT_REGISTRY_PATH
    data = yaml.safe_load(registry.read_text(encoding="utf-8")) or {}
    tags = {str(t).strip() for t in data.get("tags") or [] if str(t).strip()}
    synonyms = {str(k).strip(): str(v).strip() for k, v in (data.get("synonyms") or {}).items()}
    unknown = sorted(v for v in synonyms.values() if v not in tags)
    if unknown:
        raise ValueError(f"{registry}: synonyms point to unlisted tags: {unknown}")
    return tags, synonyms


def similar_tags(tag: str, approved: set[str]) -> list[str]:
    """Approved tags that look like the same concept: same text ignoring case and
    spaces, or one containing the other (e.g. 房地產 / 澳洲房地產)."""
    norm = tag.casefold().replace(" ", "")
    matches = []
    for other in approved:
        o = other.casefold().replace(" ", "")
        if o == norm or (min(len(o), len(norm)) >= 2 and (o in norm or norm in o)):
            matches.append(other)
    return sorted(matches)
