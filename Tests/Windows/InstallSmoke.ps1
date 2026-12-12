$ErrorActionPreference = 'Stop'
if ($env:GITHUB_ACTIONS -ne 'true') { throw 'Run on a fresh Windows CI runner only.' }
$folder = Join-Path $env:LOCALAPPDATA 'DevWords'
if (Test-Path $folder) { throw 'Install directory already exists' }
$setup = Start-Process .build/DevWords-Setup.exe -ArgumentList '--install' -PassThru
if (!$setup.WaitForExit(20000) -or $setup.ExitCode -ne 0) { throw 'Installation failed' }
Start-Sleep -Seconds 3
$process = Get-Process DevWords | Where-Object Path -eq (Join-Path $folder 'DevWords.exe')
if (!$process) { throw 'No running tray process' }
if (!(Test-Path (Join-Path ([Environment]::GetFolderPath('Programs')) 'DevWords.lnk'))) { throw 'Missing shortcut' }
if (!(Select-String -Path (Join-Path $folder 'terms.txt') -Pattern '^fifo ')) { throw 'Missing dictionary' }
Stop-Process -Id $process.Id
