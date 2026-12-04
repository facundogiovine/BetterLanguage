# Export QuestieDB quest names to Lua
param(
	[string]$Toc = "D:\Games\World of Warcraft\_forever_\Interface\AddOns\QuestieDB\QuestieDB_Forever.toc",
	[string]$Out = (Join-Path $PSScriptRoot "questie_quests.lua")
)

$utf8 = New-Object Text.UTF8Encoding $false
$sb = New-Object Text.StringBuilder
[void]$sb.Append("return {`n")
$count = 0
foreach ($line in [IO.File]::ReadAllLines($Toc)) {
	if ($line -match '^## X-Quest-(\d+)-S: (.+)$') {
		$bytes = [Convert]::FromBase64String($matches[2])
		# CBOR map, key 1, string
		$i = 0
		$info = $bytes[$i] -band 0x1F
		if (($bytes[$i] -shr 5) -ne 5) { continue }
		if ($info -eq 24) { $i += 2 } elseif ($info -lt 24) { $i += 1 } else { continue }
		if ($bytes[$i] -ne 1) { continue }
		$i += 1
		$major = $bytes[$i] -shr 5
		if ($major -ne 2 -and $major -ne 3) { continue }
		$info = $bytes[$i] -band 0x1F
		if ($info -lt 24) { $length = $info; $start = $i + 1 }
		elseif ($info -eq 24) { $length = $bytes[$i + 1]; $start = $i + 2 }
		elseif ($info -eq 25) { $length = $bytes[$i + 1] * 256 + $bytes[$i + 2]; $start = $i + 3 }
		else { continue }
		if ($start + $length -gt $bytes.Length) { continue }
		$name = $utf8.GetString($bytes, $start, $length)
		$name = $name.Replace('\', '\\').Replace('"', '\"').Replace("`n", '\n').Replace("`r", '')
		[void]$sb.Append("`t[$($matches[1])] = `"$name`",`n")
		$count++
	}
}
[void]$sb.Append("}`n")
[IO.File]::WriteAllText($Out, $sb.ToString(), $utf8)
Write-Output "Wrote $count quest names to $Out"
