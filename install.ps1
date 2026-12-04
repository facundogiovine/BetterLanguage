# Copy addon into WoW Forever
$source = Join-Path $PSScriptRoot "BetterLanguage"
$target = "D:\Games\World of Warcraft\_forever_\Interface\AddOns\BetterLanguage"

if (-not $target.EndsWith("\AddOns\BetterLanguage")) {
	Write-Error "Refusing to write outside AddOns\BetterLanguage"
	exit 1
}

robocopy $source $target /MIR /NFL /NDL /NJH /NP | Out-Null
if ($LASTEXITCODE -ge 8) {
	Write-Error "robocopy failed with code $LASTEXITCODE"
	exit 1
}
Write-Output "Installed to $target"
