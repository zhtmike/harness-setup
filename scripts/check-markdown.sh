#!/usr/bin/env bash
# check-markdown.sh — lint the repo's markdown for the defects edits accumulate.
# Flags, per file:line:
#   • a blockquote prose line directly after another (`> a` then `> b` fuse
#     into one paragraph under CommonMark — a bare `>` line must separate them)
#   • tab characters (every fence in these docs indents with spaces)
#   • trailing whitespace (including the `> ` form of a blank quoted line)
#   • an unclosed code fence (it would suspend the first check for the file's rest)
# Exit 0 when clean, 1 when any issue is flagged, 2 on usage error (nothing to
# check, a path that is not a file or directory, not a git repository).
#
# Usage: ./check-markdown.sh [path ...]     (default: every tracked *.md under the cwd)

set -u

if [ "$#" -gt 0 ]; then
    paths=("$@")
    set --
    for p in "${paths[@]}"; do
        if [ -d "$p" ]; then
            while IFS= read -r f; do set -- "$@" "$f"; done < <(find "$p" -name '*.md' -type f)
        elif [ -f "$p" ]; then
            set -- "$@" "$p"
        else
            printf 'check-markdown: not a file or directory: %s\n' "$p" >&2
            exit 2
        fi
    done
else
    tracked=$(git ls-files -- '*.md') || exit 2
    [ -n "$tracked" ] || { printf 'check-markdown: no markdown files to check\n' >&2; exit 2; }
    while IFS= read -r f; do set -- "$@" "$f"; done <<< "$tracked"
fi
[ "$#" -gt 0 ] || { printf 'check-markdown: no markdown files to check\n' >&2; exit 2; }

awk '
function fence(s,    run) {
    if (match(s, /^ {0,3}(`{3,}|~{3,})/)) {
        run = substr(s, RSTART, RLENGTH); sub(/^ */, "", run)
        fc = substr(run, 1, 1)
        return length(run)
    }
    return 0
}
# A line that is a blockquote paragraph — not a separator (`>`), list item,
# heading, table row, thematic break, nested quote or fence inside the quote.
function is_prose(line,    s) {
    if (line !~ /^>/) return 0
    s = line; sub(/^> ?/, "", s)
    if (s == "" || s ~ /^(`{3,}|~{3,})/) return 0
    if (s ~ /^([-*+]|[0-9]+[.)]) /) return 0
    if (s ~ /^#{1,6} / || s ~ /^\|/ || s ~ /^>/) return 0
    if (s ~ /^(-{3,}|\*{3,}|_{3,}) *$/) return 0
    return 1
}
BEGIN { TAB = sprintf("\t"); issues = 0; curfile = "" }
FNR == 1 {
    if (curfile != "" && infence) { printf "%s:%d: unclosed code fence\n", curfile, fline; issues++ }
    infence = 0; quoted_fence = 0; prev_prose = 0; curfile = FILENAME
}
{
    line = $0
    if (index(line, TAB)) { printf "%s:%d: tab character\n", FILENAME, FNR; issues++ }
    if (line ~ ("[ " TAB "]+$")) { printf "%s:%d: trailing whitespace\n", FILENAME, FNR; issues++ }

    # Inside a fence the quote prefix means nothing — unless the fence itself
    # is quoted, in which case its lines carry it too.
    s = line
    if (!infence || quoted_fence) sub(/^> ?/, "", s)
    n = fence(s)
    if (!infence) {
        if (n > 0) { infence = 1; flen = n; fchar = fc; fline = FNR; quoted_fence = (line ~ /^>/) }
    } else if (n > 0 && fc == fchar && n >= flen && s ~ /^ {0,3}(`{3,}|~{3,}) *$/) {
        infence = 0; quoted_fence = 0
    }

    prose = (infence || n > 0) ? 0 : is_prose(line)
    if (prose && prev_prose) {
        printf "%s:%d: blockquote paragraph fused with line %d (separate with a > line)\n", FILENAME, FNR, FNR - 1
        issues++
    }
    prev_prose = prose
}
END {
    if (infence) { printf "%s:%d: unclosed code fence\n", curfile, fline; issues++ }
    exit issues > 0 ? 1 : 0
}
' "$@"
status=$?
if [ "$status" -eq 0 ]; then
    printf 'check-markdown: ok (%d file%s)\n' "$#" "$([ "$#" -eq 1 ] && printf '' || printf 's')"
fi
exit "$status"
