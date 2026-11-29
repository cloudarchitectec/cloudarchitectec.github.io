#!/usr/bin/env bash
# Post-build checks for Hugo output. Used by PR CI and deploy workflow.
# Usage: PUBLIC_DIR=public ./scripts/verify-build.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=ensure-venv.sh
source "$SCRIPT_DIR/ensure-venv.sh"

PUBLIC_DIR="${PUBLIC_DIR:-public}"

echo "=== POST-BUILD CHECKS (${PUBLIC_DIR}) ==="

[ -f "${PUBLIC_DIR}/CNAME" ] && echo "✅ CNAME present" \
  || (echo "❌ CNAME missing from ${PUBLIC_DIR}/" && exit 1)

if command -v xmllint &>/dev/null; then
  xmllint --noout "${PUBLIC_DIR}/index.xml" && echo "✅ RSS valid" \
    || (echo "❌ RSS invalid" && exit 1)
fi

grep -q 'media:content' "${PUBLIC_DIR}/index.xml" \
  && grep -q '/posts/.*/images/' "${PUBLIC_DIR}/index.xml" \
  && echo "✅ RSS has cover media:content with post bundle URLs" \
  || (echo "❌ RSS missing media:content — check layouts/_default/rss.xml" && exit 1)

grep -qF "@waline/client" "${PUBLIC_DIR}/posts/"*/index.html \
  && echo "✅ Waline embed present in posts" \
  || (echo "❌ Waline embed not found — check comments = true in hugo.toml" && exit 1)

grep -qF "comments.cloudarchitectec.com" "${PUBLIC_DIR}/posts/"*/index.html \
  && echo "✅ Comment server URL present in posts" \
  || (echo "❌ Comment server URL not found" && exit 1)

grep -Eq "lang:[[:space:]]*['\"]zh-TW['\"]" "${PUBLIC_DIR}/posts/"*/index.html \
  && echo "✅ Waline zh-TW locale present in posts" \
  || (echo "❌ Waline zh-TW locale not found" && exit 1)

grep -qF 'post-nudge--subscribe' "${PUBLIC_DIR}/posts/"*/index.html \
  && echo "✅ Subscribe nudge present in posts" \
  || (echo "❌ Subscribe nudge not found — check partials/post-footer.html" && exit 1)

grep -q 'dashboard.mailerlite.com/jsonp/2459287/forms/190870271382520893/subscribe' "${PUBLIC_DIR}/index.html" \
  && echo "✅ MailerLite subscribe action present on homepage" \
  || (echo "❌ MailerLite subscribe action not found — check partials/home/newsletter.html" && exit 1)

grep -qF "related-posts" "${PUBLIC_DIR}/posts/"*/index.html \
  && echo "✅ Related posts block present in built posts" \
  || (echo "❌ Related posts block missing — check layouts/partials/related_posts.html" && exit 1)

grep -qF "轉職工程師日記系列" "${PUBLIC_DIR}/posts/2019-08-29-how-to-position-yourself/index.html" \
  && echo "✅ Series nav present on episodic post" \
  || (echo "❌ Series nav missing on episodic post — check layouts/partials/series_nav.html" && exit 1)

EPISODE_TERM="${PUBLIC_DIR}/episodeseries/轉職工程師日記/index.html"
[ -f "$EPISODE_TERM" ] || (echo "❌ Episode series term page missing: $EPISODE_TERM" && exit 1)
grep -qF 'series-term-list' "$EPISODE_TERM" \
  || (echo "❌ Episode series term page not rendered by layouts/episodeseries/term.html" && exit 1)
echo "✅ Episode series taxonomy term page built with the series template"

CATEGORY_TERM="${PUBLIC_DIR}/categories/轉職工程師日記/index.html"
[ -f "$CATEGORY_TERM" ] || (echo "❌ Career category term page missing: $CATEGORY_TERM" && exit 1)
CANONICAL_EPISODE_URL="https://cloudarchitectec.com/episodeseries/%E8%BD%89%E8%81%B7%E5%B7%A5%E7%A8%8B%E5%B8%AB%E6%97%A5%E8%A8%98/"
grep -q "rel=canonical href=${CANONICAL_EPISODE_URL}" "$CATEGORY_TERM" \
  && grep -q "rel=canonical href=${CANONICAL_EPISODE_URL}" "$EPISODE_TERM" \
  && echo "✅ Career category canonical points to its episode-series page" \
  || (echo "❌ Career category and episode-series canonical URLs do not match" && exit 1)

HOME_PAGINATION_REDIRECT="${PUBLIC_DIR}/page/index.html"
HOME_URL="https://cloudarchitectec.com/"
[ -f "$HOME_PAGINATION_REDIRECT" ] \
  && grep -q "http-equiv=refresh content=\"0; url=${HOME_URL}\"" "$HOME_PAGINATION_REDIRECT" \
  && grep -q "rel=canonical href=${HOME_URL}" "$HOME_PAGINATION_REDIRECT" \
  && echo "✅ Obsolete homepage pagination URL redirects and canonicalises to the homepage" \
  || (echo "❌ Obsolete homepage pagination redirect or canonical URL missing or incorrect" && exit 1)

RETIRED_TAG_REDIRECT="${PUBLIC_DIR}/tags/旅遊/index.html"
RETIRED_TAG_TARGET="https://cloudarchitectec.com/categories/%E6%97%85%E8%A1%8C%E7%B4%80%E9%8C%84/"
[ -f "$RETIRED_TAG_REDIRECT" ] \
  && grep -q "http-equiv=refresh content=\"0; url=${RETIRED_TAG_TARGET}\"" "$RETIRED_TAG_REDIRECT" \
  && grep -q "rel=canonical href=${RETIRED_TAG_TARGET}" "$RETIRED_TAG_REDIRECT" \
  && echo "✅ Retired tag page redirects and canonicalises to its replacement" \
  || (echo "❌ Retired tag redirect or canonical URL missing or incorrect" && exit 1)

PE_POST_RETIRED="${PUBLIC_DIR}/posts/2025-11-18-pe2-one-on-one-with-manager/index.html"
[ ! -e "$PE_POST_RETIRED" ] \
  && echo "✅ Retired PE-series URL is not generated" \
  || (echo "❌ Retired PE-series URL is still generated" && exit 1)

PORTFOLIO_CAREER_ZH="${PUBLIC_DIR}/portfolio/career-zh/index.html"
PORTFOLIO_CAREER_EN="${PUBLIC_DIR}/portfolio/career-en/index.html"
PORTFOLIO_STORY="${PUBLIC_DIR}/portfolio/story/index.html"
PORTFOLIO_ROOT="${PUBLIC_DIR}/portfolio/index.html"

for page in "$PORTFOLIO_CAREER_ZH" "$PORTFOLIO_CAREER_EN" "$PORTFOLIO_STORY"; do
  [ -f "$page" ] || (echo "❌ Portfolio page missing: $page" && exit 1)
done
grep -q 'refresh' "$PORTFOLIO_ROOT" \
  && grep -q 'career-zh' "$PORTFOLIO_ROOT" \
  && echo "✅ Portfolio root redirects to career-zh" \
  || (echo "❌ Portfolio root missing redirect to career-zh" && exit 1)

grep -q 'cv-page' "$PORTFOLIO_CAREER_ZH" \
  && grep -q '大家好，我是 EC' "$PORTFOLIO_CAREER_ZH" \
  && grep -q 'Shell Energy Australia' "$PORTFOLIO_CAREER_ZH" \
  && grep -q 'cv-tags' "$PORTFOLIO_CAREER_ZH" \
  && grep -q '/consultation/' "$PORTFOLIO_CAREER_ZH" \
  && echo "✅ Portfolio career-zh page built" \
  || (echo "❌ Portfolio career-zh missing expected content" && exit 1)

grep -q '個人經歷' "$PORTFOLIO_STORY" \
  && grep -q '/consultation/' "$PORTFOLIO_STORY" \
  && echo "✅ Portfolio story page built" \
  || (echo "❌ Portfolio story missing expected content" && exit 1)

CONSULTATION_PAGE="${PUBLIC_DIR}/consultation/index.html"
[ -f "$CONSULTATION_PAGE" ] || (echo "❌ Consultation page missing: $CONSULTATION_PAGE" && exit 1)
grep -q 'consultation-hero' "$CONSULTATION_PAGE" \
  && grep -q 'consultation-testimonial-card' "$CONSULTATION_PAGE" \
  && grep -q 'Alison' "$CONSULTATION_PAGE" \
  && grep -q 'cal.com/cloudarchitectec/career-consultation' "$CONSULTATION_PAGE" \
  && echo "✅ Consultation landing page built" \
  || (echo "❌ Consultation page missing expected content" && exit 1)

CONSULTATION_ALIAS="${PUBLIC_DIR}/posts/2018-01-03-ec-consultation/index.html"
[ -f "$CONSULTATION_ALIAS" ] || (echo "❌ Consultation alias redirect missing" && exit 1)
grep -q 'consultation' "$CONSULTATION_ALIAS" \
  && echo "✅ Consultation alias redirect built" \
  || (echo "❌ Consultation alias redirect missing target" && exit 1)

grep -q '>Experience<' "$PORTFOLIO_CAREER_EN" \
  && echo "✅ Portfolio career-en page built" \
  || (echo "❌ Portfolio career-en missing expected content" && exit 1)

TAG_LIST="${PUBLIC_DIR}/tags/devops-工程師/index.html"
[ -f "$TAG_LIST" ] || (echo "❌ Tag list page not built: $TAG_LIST" && exit 1)

grep -q 'entry-header' "$TAG_LIST" \
  && echo "✅ Tag list page has entry-header (post titles)" \
  || (echo "❌ Tag list missing entry-header — check layouts/_default/list.html" && exit 1)

if grep -q 'post-meta-enhanced' "$TAG_LIST" && ! grep -q 'entry-header' "$TAG_LIST"; then
  echo "❌ Tag list has orphan post-meta-enhanced without titles"
  exit 1
else
  echo "✅ Tag list layout OK"
fi

if grep -rE '<img[^>]*[[:space:]]src=\\?"?images/' "${PUBLIC_DIR}/posts/"*/index.html; then
  echo "❌ Unresolved image src in built HTML (PaperMod could not resolve bundle resource)"
  exit 1
fi
echo "✅ All post images resolved in built HTML"

SITEMAP="${PUBLIC_DIR}/sitemap.xml"
[ -f "$SITEMAP" ] || (echo "❌ sitemap.xml missing from ${PUBLIC_DIR}/" && exit 1)
if command -v xmllint &>/dev/null; then
  xmllint --noout "$SITEMAP" && echo "✅ sitemap.xml valid" \
    || (echo "❌ sitemap.xml invalid" && exit 1)
fi
grep -q '2025-10-04-goodbye-medium' "$SITEMAP" \
  && echo "✅ sitemap contains stable post slug" \
  || (echo "❌ sitemap missing stable post slug" && exit 1)

for URL in 'https://cloudarchitectec.com/portfolio/' 'https://cloudarchitectec.com/categories/%E6%B5%B7%E5%A4%96%E8%81%B7%E5%A0%B4/'; do
  if grep -Fq "<loc>${URL}</loc>" "$SITEMAP"; then
    echo "❌ sitemap contains redirect URL: $URL"
    exit 1
  fi
done
for URL in 'https://cloudarchitectec.com/portfolio/career-zh/' 'https://cloudarchitectec.com/categories/%E6%BE%B3%E6%B4%B2%E8%81%B7%E5%A0%B4/'; do
  grep -Fq "<loc>${URL}</loc>" "$SITEMAP" \
    || (echo "❌ sitemap missing destination URL: $URL" && exit 1)
done
echo "✅ sitemap contains redirect destinations, not redirect pages"

ROBOTS="${PUBLIC_DIR}/robots.txt"
[ -f "$ROBOTS" ] || (echo "❌ robots.txt missing from ${PUBLIC_DIR}/" && exit 1)
grep -qi 'Sitemap:' "$ROBOTS" \
  && echo "✅ robots.txt references sitemap" \
  || (echo "❌ robots.txt missing Sitemap directive" && exit 1)

PUBLIC_DIR="${PUBLIC_DIR}" "$VENV_PYTHON" <<'PY'
from pathlib import Path
import os
import re
import sys

content = Path("content/posts")
public = Path(os.environ["PUBLIC_DIR"]) / "posts"
leaked = []
for md in sorted(content.glob("*/index.md")):
    text = md.read_text(encoding="utf-8")
    if re.search(r"^draft:\s*true\s*$", text, re.MULTILINE):
        slug = md.parent.name
        if (public / slug).exists():
            leaked.append(slug)
if leaked:
    print("❌ Draft posts leaked into public/:", ", ".join(leaked[:10]))
    if len(leaked) > 10:
        print(f"   ... and {len(leaked) - 10} more")
    sys.exit(1)
print("✅ No draft posts in public/")
PY

PUBLIC_DIR="${PUBLIC_DIR}" "$VENV_PYTHON" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import os
import sys

MAX_CHARS = 160


class MetaParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.description = None
        self.redirect = False

    def handle_starttag(self, tag, attrs):
        attributes = dict(attrs)
        if tag != "meta":
            return
        if attributes.get("name") == "description":
            self.description = attributes.get("content") or ""
        if (attributes.get("http-equiv") or "").lower() == "refresh":
            self.redirect = True


problems = []
for page in sorted((Path(os.environ["PUBLIC_DIR"]) / "posts").glob("*/index.html")):
    parser = MetaParser()
    parser.feed(page.read_text(encoding="utf-8"))
    if parser.redirect:
        continue
    length = len((parser.description or "").strip())
    if not 0 < length <= MAX_CHARS:
        problems.append(f"{page.parent.name}: {length} characters")
if problems:
    print(f"❌ Post meta descriptions must be 1–{MAX_CHARS} characters; add a front-matter description:")
    print("\n".join(f"   {p}" for p in problems))
    sys.exit(1)
print(f"✅ Post meta descriptions are within {MAX_CHARS} characters")
PY

HTTP_HITS="$(grep -rE '(src|href)=\\?"http://' "${PUBLIC_DIR}" --include='*.html' --include='*.xml' 2>/dev/null || true)"
if [ -n "$HTTP_HITS" ]; then
  FILTERED="$(echo "$HTTP_HITS" | grep -vE \
    'googletagmanager\.com|google-analytics\.com|googleapis\.com|gstatic\.com|dashboard\.mailerlite\.com|donate\.stripe\.com|buy\.stripe\.com|unpkg\.com|comments\.cloudarchitectec\.com|www\.w3\.org|schema\.org|xmlns|purl\.org|search\.yahoo\.com|creativecommons\.org|opensource\.org|gohugo\.io|github\.com/adityatelange|threads\.com|linkedin\.com|unsplash\.com|twitter\.com|facebook\.com' || true)"
  if [ -n "$FILTERED" ]; then
    echo "❌ Insecure http:// asset references in built output:"
    echo "$FILTERED" | head -20
    exit 1
  fi
fi
echo "✅ No unexpected http:// asset references"

echo "=== CHECKS DONE ==="
