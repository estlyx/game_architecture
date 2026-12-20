Set-Location $PSScriptRoot
$ErrorActionPreference = 'Stop'
& g++ -std=c++17 -Istarter tests.cpp -o tests.exe
if ($LASTEXITCODE -ne 0) { throw 'Compile failed' }
& ./tests.exe
if ($LASTEXITCODE -ne 0) { throw 'Tests failed' }
foreach ($d in @((Get-Item starter)) + @(Get-ChildItem checkpoints -Directory)) {
 & g++ -std=c++17 "$($d.FullName)/main.cpp" -o lab.exe
 if ($LASTEXITCODE -ne 0) { throw 'Compile failed' }
 foreach ($mode in @('fps','clock','fall','loop','load')) { & ./lab.exe $mode | Out-Null; if ($LASTEXITCODE -ne 0) { throw 'Run failed' } }
 Write-Output "PASS $($d.Name)"
}
