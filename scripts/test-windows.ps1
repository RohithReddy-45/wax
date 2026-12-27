# Installs the Windows download from a folder of release files, served on this machine, then
# removes it. Run by CI; needs Python for the little web server.
param([Parameter(Mandatory)][string]$Release)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$release = (Resolve-Path $Release).Path
function Expect([bool]$ok, [string]$what) { if (-not $ok) { throw "failed: $what" }; Write-Host "ok: $what" }

$server = Start-Process python -ArgumentList '-m', 'http.server', '8000', '--bind', '127.0.0.1', '--directory', $release -PassThru -WindowStyle Hidden
Start-Sleep 3
try {
    $env:WAX_BASE_URL = 'http://127.0.0.1:8000'
    $exe = "$env:LOCALAPPDATA\Programs\wax\wax.exe"

    & "$repo\install.ps1"
    Expect (Test-Path $exe) 'installed to the default folder'
    $path = (Get-Item 'HKCU:\Environment').GetValue('Path', '', 'DoNotExpandEnvironmentNames')
    Expect (($path -split ';') -contains (Split-Path $exe)) 'added to the user PATH'

    & $exe --help; Expect ($LASTEXITCODE -eq 0) 'help prints'
    $frame = & $exe --dir $repo --dump --size 120x34 | Out-String
    Write-Host $frame
    Expect ($LASTEXITCODE -eq 0 -and $frame -match 'library') 'a frame prints'
    & $exe status; Expect ($LASTEXITCODE -eq 0) 'status answers with no player'

    # A pretend newer release. The program replaces itself while it is running.
    Copy-Item "$repo\install.ps1" "$release\install.ps1"
    '{"tag_name": "v99.0.0"}' | Set-Content "$release\newer.json"
    $env:WAX_API_URL = 'http://127.0.0.1:8000/newer.json'
    $env:WAX_RAW_URL = 'http://127.0.0.1:8000/install.ps1'
    $said = & $exe update *>&1 | Out-String
    Write-Host $said
    Expect ($LASTEXITCODE -eq 0 -and $said -match 'to 99\.0\.0') 'update finds the newer release'
    Expect ($said -match 'installed wax' -and (Test-Path $exe)) 'update replaced the running program'
    & $exe --version; Expect ($LASTEXITCODE -eq 0) 'the new copy runs'

    # A download that does not match its checksum changes nothing.
    Add-Content "$release\wax-windows-x64.zip" 'junk'
    $hash = (Get-FileHash $exe).Hash
    $refused = $false
    try { & "$repo\install.ps1" } catch { $refused = $true; Write-Host $_ }
    Expect ($refused -and (Get-FileHash $exe).Hash -eq $hash) 'a tampered download is refused'

    & "$repo\uninstall.ps1"
    Expect (-not (Test-Path $exe)) 'uninstalled'
    $path = (Get-Item 'HKCU:\Environment').GetValue('Path', '', 'DoNotExpandEnvironmentNames')
    Expect (($path -split ';') -notcontains (Split-Path $exe)) 'removed from the user PATH'
}
finally { Stop-Process -Id $server.Id -Force }

# The last command checked was one meant to fail; its exit status is not the verdict.
exit 0
