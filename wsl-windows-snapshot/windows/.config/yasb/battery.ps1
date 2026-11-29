# battery.ps1 - drop-in-ish replacement for YASB's built-in yasb.battery.BatteryWidget, used by
# a yasb.custom.CustomWidget so the whole widget can be hidden (exec_options.hide_empty: true)
# when the battery is charging/plugged in AND above the "high" threshold (>95%, i.e. the same
# "full" tier the native widget already computes from status_thresholds below).
#
# IMPORTANT DESIGN CONSTRAINT (found 2026-09-10, three rounds in): YASB's CustomWidget cannot
# safely combine hide_empty with a label that pulls individual fields out of JSON
# (e.g. "{data[icon]}"). _update_label() calls .format(data=self._exec_data) BEFORE checking
# whether to hide, all inside one shared try/except - when the widget should hide, this script
# prints nothing, self._exec_data becomes falsy (None for JSON mode), and ANY subscript-style
# placeholder raises before the visibility check ever runs, leaving the widget stuck visible
# showing the raw unformatted template text forever (every subsequent tick hits the same
# exception). True for every falsy JSON value (None, {}, "", 0 - all non-subscriptable or
# missing the key) - not fixable by changing what the script emits under JSON mode. The only
# genuinely safe pattern (confirmed against vpn.ps1, which never crashes) is a bare {data}
# placeholder with NO bracket/key access - that's just str(value), which never throws.
#
# So: exec_options.return_format is "string", this script emits ONE plain line (the complete
# compact label text "<icon> <percent>%"), and config.yaml's label/label_alt are both just
# "{data}". Per-user decision (2026-09-10): compact-only, no click-through power/time detail -
# that was dropped rather than risk reintroducing the crash.
#
# ANOTHER GOTCHA (found 2026-09-10): exec_options.encoding must NOT be set on this widget while
# return_format is "string". YASB's own CustomWorker.run() has a real bug: when encoding is
# set, subprocess.Popen(..., encoding=...) returns text-mode stdout (already a str), but the
# non-JSON branch unconditionally calls output.decode("utf-8") on it anyway - decode() doesn't
# exist on str, so that throws inside the worker thread and the widget silently stops updating,
# forever, with no visible error. Leaving encoding unset (Popen gets encoding=None) keeps
# stdout as raw bytes, which .decode("utf-8") then handles correctly - so THIS script is
# responsible for actually emitting valid UTF-8 bytes for the icon glyph (see
# [Console]::OutputEncoding below), since nothing on the YASB config side can help with that
# under string mode.
#
# Emits one line of plain text, or nothing at all (which, combined with hide_empty: true, hides
# the widget) when there's no battery or the hide condition above is met.

$ErrorActionPreference = 'SilentlyContinue'
# No BOM - a leading BOM would decode to a literal U+FEFF character prepended to the label text.
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
Add-Type -AssemblyName System.Windows.Forms

$power = [System.Windows.Forms.SystemInformation]::PowerStatus
$noBattery = ([int]$power.BatteryChargeStatus -band [int][System.Windows.Forms.BatteryChargeStatus]::NoSystemBattery) -ne 0
if (-not $power -or $noBattery) {
    # No battery on this system (e.g. desktop) - stay silent, same effect as the native
    # widget's hide_unsupported: true.
    exit
}

$percent = [int][math]::Round($power.BatteryLifePercent * 100)
$acOnline = $power.PowerLineStatus -eq [System.Windows.Forms.PowerLineStatus]::Online
$isCharging = ([int]$power.BatteryChargeStatus -band [int][System.Windows.Forms.BatteryChargeStatus]::Charging) -ne 0
$charging = $isCharging -or $acOnline

# status_thresholds from config.yaml - keep in sync if that block is ever edited.
$critical = 10
$low = 25
$medium = 75
$high = 95

if ($percent -le $critical) { $tier = 'critical' }
elseif ($percent -le $low) { $tier = 'low' }
elseif ($percent -le $medium) { $tier = 'medium' }
elseif ($percent -le $high) { $tier = 'high' }
else { $tier = 'full' }

# --- the hiding rule: charging/plugged in AND above 95% (the "full" tier) ---
if ($charging -and $tier -eq 'full') {
    exit
}

# status_icons codepoints from config.yaml.
$iconCodepoints = @{
    charging = 0xf0e7
    critical = 0xf244
    low      = 0xf243
    medium   = 0xf242
    high     = 0xf241
    full     = 0xf240
}
$iconCp = if ($charging) { $iconCodepoints.charging } else { $iconCodepoints[$tier] }
$icon = [char]$iconCp

Write-Output ("{0} {1}%" -f $icon, $percent)
