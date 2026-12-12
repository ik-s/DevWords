$ErrorActionPreference = 'Stop'
$env:PYTHONUTF8 = "1"
Set-Location (Join-Path $PSScriptRoot '..')
New-Item -ItemType Directory .build -Force | Out-Null
python scripts/dictionary.py --output .build/terms.txt
if ($LASTEXITCODE) { throw 'Dictionary validation failed' }
dotnet run --project Tests/Windows -c Release
if ($LASTEXITCODE) { throw 'Engine tests failed' }
dotnet build Windows -c Release
if ($LASTEXITCODE) { throw 'App build failed' }
Copy-Item Windows/bin/Release/net48/DevWords.exe .build/DevWords-Setup.exe -Force
$result = Start-Process .build/DevWords-Setup.exe -ArgumentList '--self-test' -Wait -PassThru
if ($result.ExitCode -ne 0) { throw 'Embedded dictionary test failed' }
