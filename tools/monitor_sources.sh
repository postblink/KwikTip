#!/usr/bin/env bash
# monitor_sources.sh — Daily check for KwikTip source updates
#
# Monitors YouTube RSS feeds and web pages for changes relevant to KwikTip tip content.
# Run via system cron; results appended to tools/.monitor/updates.md
#
# Setup (one-time):
#   chmod +x tools/monitor_sources.sh
#   crontab -e
#   Add: 0 9 * * * /home/postblink/Dev\ Projects/KwikTip/tools/monitor_sources.sh
#
# Read updates:
#   cat tools/.monitor/updates.md

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STATE_DIR="$SCRIPT_DIR/.monitor/state"
REPORT="$SCRIPT_DIR/.monitor/updates.md"

mkdir -p "$STATE_DIR"

TIMESTAMP=$(date -u +"%Y-%m-%d %H:%M UTC")
NEW_ITEMS=0
UNAVAILABLE_CHECKS=0
REBASELINED=0

# Icy Veins answers curl's default user agent with HTTP 403. Identify the monitor instead.
USER_AGENT="KwikTip-source-monitor/1.0 (+https://github.com/postblink/KwikTip)"

# ── Helpers ──────────────────────────────────────────────────────────────────

log() { echo "[$(date +%H:%M:%S)] $*" >&2; }

append() { printf '%s\n' "$1" >> "$REPORT"; }

unavailable() {
    local name="$1"
    local reason="$2"
    UNAVAILABLE_CHECKS=$((UNAVAILABLE_CHECKS + 1))
    log "WARN: $reason for $name"
    append "- **[Coverage/$name]** Unavailable: $reason; baseline not updated."
}

# ── YouTube RSS ──────────────────────────────────────────────────────────────
# YouTube exposes a plain-XML Atom feed per channel — no JS required.
# Feed URL: https://www.youtube.com/feeds/videos.xml?channel_id=CHANNEL_ID

check_youtube() {
    local name="$1"
    local channel_id="$2"
    local url="https://www.youtube.com/feeds/videos.xml?channel_id=${channel_id}"
    local state="$STATE_DIR/yt_${name}.xml"
    local tmp="$STATE_DIR/yt_${name}.tmp"

    log "Checking YouTube: $name"
    if ! curl -sf --max-time 15 "$url" -o "$tmp"; then
        rm -f "$tmp"
        unavailable "YouTube/$name" "feed fetch failed"
        return
    fi

    if [[ -f "$state" ]]; then
        # Compare video IDs line by line; new ones are in tmp but not in state
        while IFS= read -r vid_id; do
            [[ -z "$vid_id" ]] && continue
            if ! grep -qF -- "$vid_id" "$state"; then
                local title published
                title=$(grep -A 20 -- "$vid_id" "$tmp" | grep -oP '(?<=<title>)[^<]+' | head -1)
                published=$(grep -A 20 -- "$vid_id" "$tmp" | grep -oP '(?<=<published>)[^<]+' | head -1)
                append "- **[YouTube/$name]** [${title}](https://youtu.be/${vid_id}) — ${published:0:10}"
                NEW_ITEMS=$((NEW_ITEMS + 1))
            fi
        done < <(grep -oP '(?<=<yt:videoId>)[^<]+' "$tmp")
    else
        append "- **[YouTube/$name]** Initial snapshot taken (${TIMESTAMP})"
    fi

    mv "$tmp" "$state"
}

# ── Web page hash check ───────────────────────────────────────────────────────
# Hashes the visible text only. Scripts, styles and markup attributes carry
# analytics, ads and nonces that change between requests without the guide changing.
# Prints "<md5> <text length>".

page_text_hash() {
    python3 -I -c '
import hashlib, re, sys
html = open(sys.argv[1], encoding="utf-8", errors="replace").read()
html = re.sub(r"(?is)<(script|style|noscript|svg|iframe)\b.*?</\1>", " ", html)
html = re.sub(r"(?s)<!--.*?-->", " ", html)
text = re.sub(r"\s+", " ", re.sub(r"(?s)<[^>]+>", " ", html)).strip()
print(hashlib.md5(text.encode()).hexdigest(), len(text))
' "$1"
}

check_page() {
    local name="$1"
    local url="$2"
    local slug
    slug=$(printf '%s' "$name" | tr '/ ' '__')
    local state="$STATE_DIR/page_${slug}.texthash"
    local legacy_state="$STATE_DIR/page_${slug}.hash"
    local tmp="$STATE_DIR/page_${slug}.tmp"

    log "Checking page: $name"

    local http_code curl_status
    if http_code=$(curl -s --max-time 20 -A "$USER_AGENT" -o "$tmp" -w "%{http_code}" "$url"); then
        :
    else
        curl_status=$?
        rm -f "$tmp"
        unavailable "$name" "fetch failed (curl exit $curl_status)"
        return
    fi

    if [[ "$http_code" == "404" ]]; then
        # Page not yet published — skip silently; will be picked up once it appears
        rm -f "$tmp"
        return
    elif [[ "$http_code" != "200" ]]; then
        rm -f "$tmp"
        unavailable "$name" "HTTP $http_code"
        return
    fi

    local new_hash text_length
    if ! read -r new_hash text_length < <(page_text_hash "$tmp") || [[ -z "$new_hash" ]]; then
        rm -f "$tmp"
        unavailable "$name" "could not read the page text"
        return
    fi

    # A challenge or error page can come back as HTTP 200 with almost no text.
    if (( text_length < 2000 )); then
        rm -f "$tmp"
        unavailable "$name" "page had only $text_length characters of text"
        return
    fi

    if [[ -f "$state" ]]; then
        local old_hash
        old_hash=$(cat "$state")
        if [[ "$new_hash" != "$old_hash" ]]; then
            append "- **[Web/$name]** Content changed — <${url}>"
            NEW_ITEMS=$((NEW_ITEMS + 1))
        fi
    elif [[ -f "$legacy_state" ]]; then
        # Baseline from the older whole-page hash: not comparable, so re-take it quietly.
        rm -f "$legacy_state"
        REBASELINED=$((REBASELINED + 1))
    else
        append "- **[Web/$name]** Initial snapshot taken (${TIMESTAMP})"
    fi

    printf '%s' "$new_hash" > "$state"
    rm -f "$tmp"
}

# ── Link set check ────────────────────────────────────────────────────────────
# Reports links matching a pattern that were not on the page at the last check.
# Used for a guide index, so a new season's guides are found by their real URLs
# instead of by guessing each page's address in advance.

check_links() {
    local name="$1"
    local url="$2"
    local pattern="$3"
    local slug
    slug=$(printf '%s' "$name" | tr '/ ' '__')
    local state="$STATE_DIR/links_${slug}.txt"
    local tmp="$STATE_DIR/links_${slug}.tmp"

    log "Checking links: $name"

    local http_code curl_status
    if http_code=$(curl -s -L --max-time 20 -A "$USER_AGENT" -o "$tmp" -w "%{http_code}" "$url"); then
        :
    else
        curl_status=$?
        rm -f "$tmp"
        unavailable "$name" "fetch failed (curl exit $curl_status)"
        return
    fi
    if [[ "$http_code" != "200" ]]; then
        rm -f "$tmp"
        unavailable "$name" "HTTP $http_code"
        return
    fi

    local found
    found=$(grep -oE -- "$pattern" "$tmp" | tr -d '"' | sort -u || true)
    rm -f "$tmp"
    if [[ -z "$found" ]]; then
        unavailable "$name" "no matching links on the page"
        return
    fi

    if [[ -f "$state" ]]; then
        local link
        while IFS= read -r link; do
            [[ -z "$link" ]] && continue
            append "- **[Links/$name]** New link: ${link} — <${url}>"
            NEW_ITEMS=$((NEW_ITEMS + 1))
        done < <(comm -13 "$state" <(printf '%s\n' "$found"))
    else
        append "- **[Links/$name]** Initial snapshot taken (${TIMESTAMP})"
    fi

    printf '%s\n' "$found" > "$state"
}

# ── Run ───────────────────────────────────────────────────────────────────────

append ""
append "## ${TIMESTAMP}"

# YouTube channels
# Tactyks: author of method.gg dungeon guides; YouTube is upstream of the written text
check_youtube "Tactyks" "UC_0qsnA6yJ_DzEvKsm-XdvQ"

# Quazii: NOTE — quit WoW in January 2026 (addon plagiarism drama).
# Keeping entry here in case he returns; comment out if noise becomes a problem.
# check_youtube "Quazii" "UCXEvcv2LXzaaWJCKDPGQs8g"

# method.gg — M+ dungeon guides (written by Tactyks)
# Season 1 (still monitored for non-M+ runners)
check_page "method/windrunner-spire"           "https://www.method.gg/guides/dungeons/windrunner-spire"
check_page "method/magisters-terrace"          "https://www.method.gg/guides/dungeons/magisters-terrace"
check_page "method/maisara-caverns"            "https://www.method.gg/guides/dungeons/maisara-caverns"
check_page "method/nexus-point-xenas"          "https://www.method.gg/guides/dungeons/nexus-point-xenas"
check_page "method/algethar-academy"           "https://www.method.gg/guides/dungeons/algethar-academy"
check_page "method/pit-of-saron"               "https://www.method.gg/guides/dungeons/pit-of-saron"
check_page "method/seat-of-the-triumvirate"    "https://www.method.gg/guides/dungeons/seat-of-the-triumvirate"
check_page "method/skyreach"                   "https://www.method.gg/guides/dungeons/skyreach"
# Season 2 (active M+ rotation)
check_page "method/murder-row"                 "https://www.method.gg/guides/dungeons/murder-row"
check_page "method/den-of-nalorakk"            "https://www.method.gg/guides/dungeons/den-of-nalorakk"
check_page "method/blinding-vale"              "https://www.method.gg/guides/dungeons/the-blinding-vale"
check_page "method/voidscar-arena"             "https://www.method.gg/guides/dungeons/voidscar-arena"
check_page "method/kings-rest"                 "https://www.method.gg/guides/dungeons/kings-rest"
check_page "method/temple-of-sethraliss"       "https://www.method.gg/guides/dungeons/temple-of-sethraliss"
check_page "method/ruby-life-pools"            "https://www.method.gg/guides/dungeons/ruby-life-pools"
check_page "method/altar-of-fangs"             "https://www.method.gg/guides/dungeons/altar-of-fangs"

# Icy Veins — non-M+ dungeons (primary source for Murder Row, DoN, TBV, VA)
# Individual pages not yet published as of March 2026; 404s are skipped silently
# and will auto-detect when Icy Veins eventually publishes them.
check_page "icyveins/murder-row"               "https://www.icy-veins.com/wow/murder-row-dungeon-guide"
check_page "icyveins/den-of-nalorakk"          "https://www.icy-veins.com/wow/den-of-nalorakk-dungeon-guide"
check_page "icyveins/blinding-vale"            "https://www.icy-veins.com/wow/blinding-vale-dungeon-guide"
check_page "icyveins/voidscar-arena"           "https://www.icy-veins.com/wow/voidscar-arena-dungeon-guide"
check_page "icyveins/kings-rest"               "https://www.icy-veins.com/wow/kings-rest-dungeon-guide"
check_page "icyveins/temple-of-sethraliss"     "https://www.icy-veins.com/wow/temple-of-sethraliss-dungeon-guide"
check_page "icyveins/ruby-life-pools"          "https://www.icy-veins.com/wow/ruby-life-pools-dungeon-guide"
check_page "icyveins/altar-of-fangs"           "https://www.icy-veins.com/wow/altar-of-fangs-dungeon-guide"

# Method's guide hub lists the current season's Mythic+ guides. New links here are
# how the Season 3 guides (patch 12.2) will be noticed, whatever their addresses.
check_links "method/mythic-plus-guides"        "https://www.method.gg/guides" '/guides/dungeons/[a-z0-9-]+"'

# Single-boss raids. Wowhead's Labyrinth of Kindo'jan guide is not monitored:
# a plain fetch returns a script shell with no guide text.
check_page "method/kithix"                     "https://www.method.gg/guides/the-unbinding-of-kithix/kithix"
check_page "icyveins/kithix"                   "https://www.icy-veins.com/wow/kithix-raid-guide"
check_page "icyveins/rotmire"                  "https://www.icy-veins.com/wow/rotmire-raid-guide"

if [[ $REBASELINED -gt 0 ]]; then
    append "- **[Coverage]** Baseline re-taken for $REBASELINED page(s) after the change to text-only hashing; earlier changes on those pages are not compared."
fi

if [[ $NEW_ITEMS -eq 0 ]]; then
    if [[ $UNAVAILABLE_CHECKS -eq 0 ]]; then
        append "  _(no changes detected)_"
    else
        append "  _(no changes detected in reachable sources; $UNAVAILABLE_CHECKS check(s) unavailable)_"
    fi
fi

log "Done. $NEW_ITEMS new item(s) detected; $UNAVAILABLE_CHECKS check(s) unavailable."
