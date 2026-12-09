"""Front matter and body conventions for Hugo posts."""

from __future__ import annotations

import importlib.util
import re
from pathlib import Path

_DIR = Path(__file__).resolve().parent


def _load_cover_check():
    path = _DIR / "cover-check.py"
    spec = importlib.util.spec_from_file_location("cover_check", path)
    if spec is None or spec.loader is None:
        raise ImportError(f"Cannot load {path}")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


_cover = _load_cover_check()
parse_cover = _cover.parse_cover
split_post = _cover.split_post

FOOTER_LEGACY = re.compile(r"\{\{<\s*footer\s*>\}\}")
# The layout renders the post title as the page's only <h1>.
BODY_H1 = re.compile(r"^#[ \t]+\S", re.MULTILINE)
CODE_FENCE_BLOCK = re.compile(r"^```.*?^```", re.MULTILINE | re.DOTALL)

# Search/social preview text. Without `description`, PaperMod falls back to the
# auto summary, which can run to hundreds of characters. Posts dated before
# DESCRIPTION_REQUIRED_FROM are covered by the rendered-length gate in
# scripts/verify-build.sh instead.
DESCRIPTION_MAX_CHARS = 120
DESCRIPTION_REQUIRED_FROM = "2026-11-28"


def _load_script_module(name: str):
    path = _DIR.parent / f"{name}.py"
    spec = importlib.util.spec_from_file_location(name, path)
    if spec is None or spec.loader is None:
        raise ImportError(f"Cannot load {path}")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def _load_categories_registry():
    return _load_script_module("categories_registry")


_categories = _load_categories_registry()
ALLOWED_CATEGORIES = _categories.load_allowed_categories()
UNCATEGORISED_SERIES = _categories.load_uncategorised_series()
_tags_registry = _load_script_module("tags_registry")
APPROVED_TAGS, TAG_SYNONYMS = _tags_registry.load_registry()
SERIES_NAMES = set(_load_script_module("episodeseries_registry").load_series_list())


def get_fm_scalar(fm: str, key: str) -> str | None:
    for line in fm.splitlines():
        m = re.match(rf'^\s*{re.escape(key)}:\s*"(.*)"\s*$', line)
        if m:
            return m.group(1)
        m = re.match(rf"^\s*{re.escape(key)}:\s*'(.*)'\s*$", line)
        if m:
            return m.group(1)
        m = re.match(rf"^\s*{re.escape(key)}:\s*(.+?)\s*$", line)
        if m:
            val = m.group(1).strip()
            if val and not val.startswith(("[", "{")):
                return val
    return None


def is_draft(fm: str) -> bool:
    val = get_fm_scalar(fm, "draft")
    return val is not None and val.lower() == "true"


def get_fm_array(fm: str, key: str) -> list[str]:
    """Parse key: [\"a\", \"b\"] from front matter."""
    pattern = rf"^\s*{re.escape(key)}:\s*\[(.*)\]\s*$"
    for line in fm.splitlines():
        m = re.match(pattern, line)
        if not m:
            continue
        inner = m.group(1)
        values = re.findall(r'"([^"]+)"', inner)
        if not values:
            values = re.findall(r"'([^']+)'", inner)
        return values
    return []


def get_fm_categories(fm: str) -> list[str]:
    """Parse categories: [\"a\", \"b\"] from front matter."""
    return get_fm_array(fm, "categories")


def get_fm_episodeseries(fm: str) -> list[str]:
    """Parse episodeseries: [\"a\"] from front matter."""
    return get_fm_array(fm, "episodeseries")


def check_categories(fm: str) -> list[str]:
    errors: list[str] = []
    categories = get_fm_categories(fm)
    series = UNCATEGORISED_SERIES.intersection(get_fm_episodeseries(fm))
    if series:
        if categories:
            errors.append(
                f"posts in the {next(iter(series))!r} series must not set categories "
                "(the series page replaces the category)"
            )
        return errors
    if not categories:
        errors.append(
            "required front matter missing: categories "
            f"(allowed: {', '.join(sorted(ALLOWED_CATEGORIES))})"
        )
        return errors
    if len(categories) != 1:
        errors.append(
            f"categories must contain exactly one value (found {len(categories)}: {categories!r})"
        )
        return errors
    category = categories[0]
    if category not in ALLOWED_CATEGORIES:
        allowed = ", ".join(sorted(ALLOWED_CATEGORIES))
        errors.append(f"unknown category: {category!r} (allowed: {allowed})")
    return errors


def check_episodeseries(fm: str) -> list[str]:
    """episodeseries is optional; if present it must be a non-empty array."""
    errors: list[str] = []
    if "episodeseries:" not in fm:
        return errors
    values = get_fm_episodeseries(fm)
    if not values:
        errors.append(
            "episodeseries must be a non-empty array when set (omit the field for non-series posts)"
        )
    return errors


def check_tags(fm: str) -> list[str]:
    """Tag rules from data/tags.yaml that are unambiguous enough to block."""
    errors: list[str] = []
    for tag in get_fm_array(fm, "tags"):
        if tag in TAG_SYNONYMS:
            errors.append(f"tag {tag!r} is a retired synonym — use {TAG_SYNONYMS[tag]!r} (data/tags.yaml)")
        elif tag in ALLOWED_CATEGORIES or tag in SERIES_NAMES:
            errors.append(
                f"tag {tag!r} repeats a category or episode-series name — remove it; that page already lists the post"
            )
    return errors


def tag_warnings(text: str) -> list[str]:
    """New tags need EC's confirmation before they join data/tags.yaml."""
    fm, _ = split_post(text)
    warnings: list[str] = []
    for tag in get_fm_array(fm, "tags"):
        if tag in APPROVED_TAGS or tag in TAG_SYNONYMS or tag in ALLOWED_CATEGORIES or tag in SERIES_NAMES:
            continue
        similar = _tags_registry.similar_tags(tag, APPROVED_TAGS)
        hint = f"; similar existing tag(s): {', '.join(similar)}" if similar else ""
        warnings.append(
            f"new tag {tag!r} not in data/tags.yaml — check for an existing tag with the same meaning and confirm with EC{hint}"
        )
    return warnings


def description_errors(description: str | None, post_date: str | None, draft: bool = False) -> list[str]:
    """Front-matter description rule, shared with the blog publisher."""
    description = (description or "").strip()
    if description:
        if len(description) > DESCRIPTION_MAX_CHARS:
            return [
                f"description is {len(description)} characters "
                f"(max {DESCRIPTION_MAX_CHARS})"
            ]
        return []
    if not draft and (post_date or "")[:10] >= DESCRIPTION_REQUIRED_FROM:
        return [
            "required front matter missing: description "
            f"(max {DESCRIPTION_MAX_CHARS} characters)"
        ]
    return []


def check(text: str, dir_name: str) -> list[str]:
    """Return front matter and body convention violations."""
    fm, body = split_post(text)
    errors: list[str] = []

    for key in ("title", "date", "slug"):
        if not (get_fm_scalar(fm, key) or "").strip():
            errors.append(f"required front matter missing: {key}")

    slug = (get_fm_scalar(fm, "slug") or "").strip()
    if slug and slug != dir_name:
        errors.append(f"slug must match directory name (slug={slug!r}, dir={dir_name!r})")

    errors.extend(check_categories(fm))
    errors.extend(check_episodeseries(fm))
    errors.extend(check_tags(fm))
    errors.extend(
        description_errors(get_fm_scalar(fm, "description"), get_fm_scalar(fm, "date"), is_draft(fm))
    )

    body_stripped = body.rstrip()
    if BODY_H1.search(CODE_FENCE_BLOCK.sub("", body_stripped)):
        errors.append("body uses a level-1 heading (# ...); use ## for sections — the title is the page h1")
    if FOOTER_LEGACY.search(body_stripped):
        errors.append(
            "remove {{< footer >}} from body — post footer renders from layouts/partials/post-footer.html"
        )

    if not is_draft(fm):
        cover = parse_cover(fm)
        if not str(cover.get("image") or "").strip():
            errors.append("published post requires cover.image (or set draft: true)")

    return errors
