#!/usr/bin/env bash
# Self-test: builds a small site with the comments plugin and checks the pages.
# With Chrome (or $ORNA_CHROME), it also clicks the button; nothing is loaded from the internet.
#   ORNA=/path/to/orna (default: orna on PATH)
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
orna="${ORNA:-orna}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export ORNA_PLUGINS="$tmp/plugins"
unset ORNA_CONFIG
"$orna" plugin add "$here" >/dev/null

site="$tmp/site"
mkdir -p "$site"
printf '# Post\n\n::: comments\n' >"$site/post.orna"
printf '# Home\n' >"$site/index.orna"

fail=0
expect() { grep -qF -- "$2" "$tmp/$1" || { echo "FAIL $1: missing $2" >&2; fail=1; }; }
reject() { ! grep -qF -- "$2" "$tmp/$1" || { echo "FAIL $1: has $2" >&2; fail=1; }; }
build() { "$orna" build "$site" -o "$tmp/$1" 2>"$tmp/$1.log" || { echo "build $1 failed: $(cat "$tmp/$1.log")" >&2; exit 1; }; }
settings() { printf 'plugins:\n  comments:\n    repo: %s\n    repo-id: %s\n    category: %s\n    category-id: DIC_kwDO12\n    load: %s\n' "$@" >"$site/.ornarc"; }
chrome="${ORNA_CHROME:-$(command -v google-chrome chromium chrome-headless-shell | head -n 1 || true)}"
dom() { # page, output: the page after its scripts ran, without internet
  "$chrome" --headless --no-sandbox --disable-gpu --user-data-dir="$tmp/chrome" --host-resolver-rules='MAP * ~NOTFOUND' \
    --allow-file-access-from-files --virtual-time-budget=500 --dump-dom "file://$tmp/$1" >"$tmp/$2" 2>/dev/null
}

settings acme/blog R_kgDO12== '"Q&A <\"x\">"' click
build d1
expect d1/post.html '<meta name="orna-comments" data-repo="acme/blog" data-repo-id="R_kgDO12==" data-category="Q&amp;A &lt;'
expect d1/post.html '<div class="comments orna-comments">'
reject d1/post.html '<script async src='
reject d1/index.html 'class="comments'

for bad in 'acme|R_1|x|click|use owner/name' 'a/b|"><script>|x|click|repo-id is' 'a/b|R_1|x|maybe|use click or auto'; do
  IFS='|' read -r r i c l message <<<"$bad"
  settings "$r" "'$i'" "$c" "$l"
  if "$orna" build "$site" -o "$tmp/bad" 2>"$tmp/bad.log"; then echo "FAIL built with $bad" >&2; fail=1; fi
  expect bad.log "$message"
done

settings acme/blog R_kgDO12 General auto
build d2
rm "$site/.ornarc"
build d3
reject d3/post.html '<meta name="orna-comments"'

if [[ -n "$chrome" ]]; then
  dom d1/post.html before.html
  expect before.html '<button type="button">Show comments</button>'
  reject before.html 'src="https://giscus.app/client.js"'
  # Click, and keep the script tag giscus reads its settings from.
  sed 's#</body>#<script>new MutationObserver(function(l){l.forEach(function(m){m.addedNodes.forEach(function(n){if(n.src)document.documentElement.dataset.loaded=n.outerHTML})})}).observe(document.querySelector(".comments"),{childList:true});document.querySelector(".comments button").click()</script></body>#' \
    "$tmp/d1/post.html" >"$tmp/d1/click.html"
  dom d1/click.html after.html
  expect after.html 'data-repo=&quot;acme/blog&quot; data-repo-id=&quot;R_kgDO12==&quot;'
  expect after.html 'data-mapping=&quot;pathname&quot;'
  expect after.html 'src=&quot;https://giscus.app/client.js&quot;'
  expect after.html 'Comments could not be loaded.' # no internet in this test
  dom d2/post.html auto.html
  reject auto.html 'Show comments</button>'
  dom d3/post.html unset.html
  expect unset.html 'Comments are not set up'
else
  echo "no Chrome: the button was not tested" >&2
fi

((fail == 0)) && echo "ok comments"
exit "$fail"
