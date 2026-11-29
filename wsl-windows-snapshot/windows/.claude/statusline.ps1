# NOT USED: replaced by statusline.sh, which is shared with Claude Code on WSL.
# Kept as a fallback; settings.json now runs statusline.sh through Git Bash.
$j = $input | Out-String | ConvertFrom-Json
$r = $j.rate_limits
$ic = [System.Globalization.CultureInfo]::InvariantCulture
$fh = $r.five_hour.used_percentage.ToString($ic)
$sd = $r.seven_day.used_percentage.ToString($ic)
"[$($j.model.display_name)] 5h $fh% | 7d $sd%"