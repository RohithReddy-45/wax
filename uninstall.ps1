# Removes what install.ps1 put on this machine.
#
#   irm https://raw.githubusercontent.com/RohithReddy-45/wax/main/uninstall.ps1 | iex
#
# Your settings, saved queue and cache are kept. To remove them too, first:  $env:WAX_PURGE = '1'
# Music and playlists are never touched.
#
# $env:WAX_BIN_DIR = 'C:\dir'   where the program was installed

function Uninstall-Wax {
    $ErrorActionPreference = 'Stop'
    $bin = if ($env:WAX_BIN_DIR) { $env:WAX_BIN_DIR } else { Join-Path $env:LOCALAPPDATA 'Programs\wax' }
    $exe = Join-Path $bin 'wax.exe'
    $found = $false

    if (Test-Path $exe) {
        # Another program may share the name, so only remove one that is recognisably this one.
        if (-not (Select-String -Path $exe -SimpleMatch 'a music player for the terminal, with YouTube downloads' -Quiet)) {
            Write-Host "left $exe alone: it is a different program called wax"
        }
        else {
            try { Remove-Item -Force $exe }
            catch { throw "wax uninstall: could not remove $exe; run 'wax stop', close wax and run this again" }
            Write-Host "removed $exe"
            $found = $true
        }
    }
    if (Test-Path "$exe.old") { Remove-Item -Force "$exe.old" -ErrorAction SilentlyContinue }

    if ($found -and -not $env:WAX_BIN_DIR) {
        $key = Get-Item 'HKCU:\Environment'
        $path = $key.GetValue('Path', '', 'DoNotExpandEnvironmentNames')
        if (($path -split ';') -contains $bin) {
            $kept = ($path -split ';' | Where-Object { $_ -and $_ -ne $bin }) -join ';'
            Set-ItemProperty -Path 'HKCU:\Environment' -Name Path -Value $kept -Type ExpandString
            Write-Host "removed $bin from your PATH"
        }
        # Only when empty: anything else in there is not ours to delete.
        if ((Test-Path $bin) -and -not (Get-ChildItem -Force $bin)) { Remove-Item -Force $bin }
    }

    $settings = Join-Path $env:APPDATA 'wax'
    $local = Join-Path $env:LOCALAPPDATA 'wax'
    if ($env:WAX_PURGE -eq '1') {
        foreach ($gone in "$settings\config", "$local\data", "$local\cache", "$local\run") {
            if (Test-Path $gone) { Remove-Item -Recurse -Force $gone; Write-Host "removed $gone" }
        }
        foreach ($dir in $settings, $local) {
            if ((Test-Path $dir) -and -not (Get-ChildItem -Force $dir)) { Remove-Item -Force $dir }
        }
    }
    elseif ((Test-Path $settings) -or (Test-Path $local)) {
        Write-Host "kept your settings and queue (set `$env:WAX_PURGE = '1' to delete them)"
    }

    if ($found) { Write-Host 'wax is uninstalled' }
    else { Write-Host 'nothing to remove; if you installed somewhere else, set $env:WAX_BIN_DIR' }
}

Uninstall-Wax
