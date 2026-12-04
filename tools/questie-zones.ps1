param(
	[string]$Lookup = "D:\Games\World of Warcraft\_forever_\Interface\AddOns\Questie\Localization\lookups\lookupZones.lua",
	[string]$Out = (Join-Path $PSScriptRoot "..\BetterLanguage\Data\Zones.lua")
)

$utf8 = New-Object Text.UTF8Encoding $false
$zones = @{}
$inside = $false
foreach ($line in [IO.File]::ReadAllLines($Lookup, $utf8)) {
	if ($line -match '^l10n\.zoneLookup') { $inside = $true; continue }
	if ($inside -and $line -match '^\}') { break }
	if ($inside -and $line -match '^\s*\[(\d+)\]="(.*)",?\s*$') {
		$id = [int]$matches[1]
		if (-not $zones.Contains($id)) { $zones[$id] = $matches[2] }
	}
}

$sb = New-Object Text.StringBuilder
[void]$sb.Append("local _, ns = ...`n`nns.BUILTIN = ns.BUILTIN or {}`nns.BUILTIN.zones = {`n")
foreach ($id in ($zones.Keys | Sort-Object)) {
	[void]$sb.Append("`t[$id] = `"$($zones[$id])`",`n")
}
[void]$sb.Append("}`n")
[IO.File]::WriteAllText((Resolve-Path (Split-Path $Out)).Path + "\" + (Split-Path $Out -Leaf), $sb.ToString(), $utf8)
Write-Output "Wrote $($zones.Count) zones to $Out"
