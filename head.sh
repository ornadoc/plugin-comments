#!/usr/bin/env bash
# Prints the giscus settings for comments.js as a <meta> tag: orna gives a plugin's
# settings (ORNA_OPT_<KEY>, from the .ornarc) to head commands only, not to blocks.
#   plugins:
#     comments:
#       repo: acme/blog
#       repo-id: R_kgDOxxxxxx
#       category: Announcements
#       category-id: DIC_kwDOxxxxxxxxxx
#       load: click|auto          (default click)
#       lang: de                  (default en)
set -euo pipefail
shopt -u patsub_replacement 2>/dev/null || true # bash 5.2+ would put the matched text for the & in ${s//</&lt;}
fail() { echo "comments: $*" >&2; exit 1; }

repo="${ORNA_OPT_REPO:-}" repo_id="${ORNA_OPT_REPO_ID:-}"
category="${ORNA_OPT_CATEGORY:-}" category_id="${ORNA_OPT_CATEGORY_ID:-}"
load="${ORNA_OPT_LOAD:-click}" lang="${ORNA_OPT_LANG:-en}"

[[ -n "$repo$repo_id$category$category_id" ]] || exit 0 # not set up: the block says so
id_re='^[A-Za-z0-9_=-]+$'
[[ "$repo" =~ ^[A-Za-z0-9._-]+/[A-Za-z0-9._-]+$ ]] || fail "repo is \"$repo\", use owner/name"
[[ "$repo_id" =~ $id_re ]] || fail "repo-id is \"$repo_id\", copy it from https://giscus.app"
[[ -n "$category" ]] || fail "category is missing, copy it from https://giscus.app"
[[ "$category_id" =~ $id_re ]] || fail "category-id is \"$category_id\", copy it from https://giscus.app"
[[ "$load" == click || "$load" == auto ]] || fail "load is \"$load\", use click or auto"
[[ "$lang" =~ ^[a-z]+(-[A-Za-z]+)?$ ]] || fail "lang is \"$lang\", use a language code like de"

category="${category//&/&amp;}"
category="${category//\"/&quot;}"
category="${category//</&lt;}"
printf '<meta name="orna-comments" data-repo="%s" data-repo-id="%s" data-category="%s" data-category-id="%s" data-load="%s" data-lang="%s">\n' \
  "$repo" "$repo_id" "$category" "$category_id" "$load" "$lang"
