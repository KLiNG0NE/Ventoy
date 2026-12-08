@echo off
setlocal
echo.
echo Dieses Skript testet die SHA256-Hashwerte der ISO-Dateien in den Unterordnern.
echo Hash-Dateien: dateiname.iso --^> dateiname.iso.sha256; dateiname.sha256
echo.
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$root = (Get-Location).Path; Get-ChildItem -LiteralPath $root -Filter '*.iso' -File -Recurse | ForEach-Object { $iso = $_; $hashPath = Join-Path $iso.DirectoryName ($iso.Name + '.sha256'); if (-not (Test-Path -LiteralPath $hashPath -PathType Leaf)) { $hashPath = Join-Path $iso.DirectoryName ($iso.BaseName + '.sha256') }; if (-not (Test-Path -LiteralPath $hashPath -PathType Leaf)) { Write-Host ('FEHLT: ' + $iso.FullName); return }; $text = Get-Content -LiteralPath $hashPath -Raw; $match = [regex]::Match($text, '^\s*([0-9a-fA-F]{64})'); if (-not $match.Success) { Write-Host ('UNGÜLTIG: Hash nicht erkannt in ' + $hashPath); return }; $expected = $match.Groups[1].Value; $actual = (Get-FileHash -LiteralPath $iso.FullName -Algorithm SHA256).Hash; if ($actual -ieq $expected) { Write-Host ('OK:          ' + $iso.FullName) } else { Write-Host ('ABWEICHUNG:  ' + $iso.FullName); Write-Host ('  Erwartet:  ' + $expected); Write-Host ('  Ermittelt: ' + $actual) } }"
echo.
pause
