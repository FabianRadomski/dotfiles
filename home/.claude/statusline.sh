#!/usr/bin/env bash
# Status line for Claude Code, shared by Windows (Git Bash) and WSL.
# On Windows, jq comes from winget, whose folder may be missing from an older PATH.
[ -n "$LOCALAPPDATA" ] && PATH="$PATH:$(cygpath -u "$LOCALAPPDATA")/Microsoft/WinGet/Links"
jq -r '"[\(.model.display_name)] 5h \(.rate_limits.five_hour.used_percentage // "?")% | 7d \(.rate_limits.seven_day.used_percentage // "?")%"'
