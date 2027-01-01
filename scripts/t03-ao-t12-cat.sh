$t = Get-Clipboard -Raw
[IO.File]::WriteAllText((Join-Path (Get-Location) 'scripts\t03-ao-t12-cat.sh'), $t, (New-Object System.Text.UTF8Encoding($false)))
Test-Path .\scripts\t03-ao-t12-cat.sh
& "C:\Users\benet\AppData\Local\Programs\Git\bin\bash.exe" -n "./scripts/t03-ao-t12-cat.sh"
