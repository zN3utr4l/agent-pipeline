function Invoke-WithHeavyGateHolder([string]$ScriptPath, [string[]]$Arguments, [string]$HubRoot, [string]$LockDir, [switch]$KeepHolder) {
    $target = Join-Path $HubRoot '.heavy-gate'
    $lockPath = Get-RepoLockPath $LockDir $target
    $literalPaths = @((Join-Path $HubRoot 'bin\RunCommon.ps1'), $LockDir, $target) | ForEach-Object { "'$($_.Replace("'", "''"))'" }
    $holderCommand = ". $($literalPaths[0]); `$lock = Enter-RepoLock $($literalPaths[1]) $($literalPaths[2]) short-lived-holder; if (`$lock.Acquired) { Start-Sleep -Seconds 30; Exit-RepoLock `$lock }"
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($holderCommand))
    $holder = Start-Process -FilePath pwsh -ArgumentList '-NoProfile', '-EncodedCommand', $encoded -WindowStyle Hidden -PassThru
    try {
        $ready = [Diagnostics.Stopwatch]::StartNew()
        while (-not $holder.HasExited -and $ready.Elapsed.TotalSeconds -lt 10 -and (Get-RepoLockState $LockDir $target).Status -ne 'busy') {
            Start-Sleep -Milliseconds 50
        }
        $state = Get-RepoLockState $LockDir $target
        if ($state.Status -ne 'busy' -or $state.Owner.pid -ne $holder.Id) { throw 'heavy gate holder fixture failed to acquire the lock' }
        $output = (& pwsh -NoProfile -File $ScriptPath @Arguments 2>&1 | ForEach-Object {
            if (-not $KeepHolder -and "$_" -like 'heavy gate: waiting for the machine lock*' -and -not $holder.HasExited) {
                Start-Sleep -Milliseconds 150
                $holder.Kill()
            }
            $_
        } | Out-String)
        return [pscustomobject]@{ Output = $output; ExitCode = $LASTEXITCODE; HolderPid = $holder.Id; LockReleased = -not (Test-Path -LiteralPath $lockPath) }
    }
    finally {
        if (-not $holder.HasExited) { $holder.Kill() }
        if (-not $holder.WaitForExit(5000)) { throw 'heavy gate holder fixture did not stop' }
        $holder.Dispose()
        if (Test-Path -LiteralPath $lockPath) { Remove-Item -LiteralPath $lockPath }
    }
}
