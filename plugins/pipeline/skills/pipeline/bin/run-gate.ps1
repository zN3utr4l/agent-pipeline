[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Repo,

    [Parameter(Mandatory = $true)]
    [string]$RunDir,

    $GateCommand,

    [ValidateRange(0.001, 1440)]
    [double]$TimeoutMinutes = 20,

    [string]$LockDir,

    [ValidateRange(0, 1440)]
    [double]$HeavyGateWaitMinutes = 30
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# The executor's full gate: the registry fullGate through the launcher's own gate
# code, recorded as owner "executor" with a source fingerprint, so the launcher
# reuses a matching untimed green or red gate.json instead of running the suite again.
. (Join-Path $PSScriptRoot 'RunCommon.ps1')
$SkillRoot = Get-PipelineSkillRoot
$HubRoot = Get-PipelineHome
$repoInfo = Resolve-ExecutorTarget $HubRoot $Repo
$TimeoutMinutes = Get-GateTimeoutMinutes $repoInfo.Entry $TimeoutMinutes $PSBoundParameters.ContainsKey('TimeoutMinutes')
$RunDir = [IO.Path]::TrimEndingDirectorySeparator([IO.Path]::GetFullPath($RunDir))
if (-not $LockDir) {
    $LockDir = if ($env:PIPELINE_RUN_LOCK_DIR) { $env:PIPELINE_RUN_LOCK_DIR } else { Join-Path $HubRoot 'runs\.locks' }
}
$failurePattern = Get-GateFailurePattern $repoInfo.Entry
$gateRetries = Get-GateRetries $repoInfo.Entry (Get-ExecutorRegistry $HubRoot).Defaults
$repoLock = Enter-RepoLock $LockDir $repoInfo.Path $RunDir
if (-not $repoLock.Acquired) {
    $owner = if ($repoLock.State.Status -eq 'busy') { $repoLock.State.Owner }
    if (-not ($owner -and $owner.PSObject.Properties['runDir'] -and
        [IO.Path]::TrimEndingDirectorySeparator([string]$owner.runDir) -eq $RunDir -and (Test-AncestorProcess ([int]$owner.pid)))) {
        Write-Output "run-gate: repository lock busy ($($repoInfo.Path))"
        exit 3
    }
}
$heavyLock = $null
try {
    $briefDir = $RunDir
    if (-not $repoLock.Acquired -and $env:PIPELINE_RUN_BRIEF_DIR -and -not (Test-Path -LiteralPath (Join-Path $RunDir 'brief.gate.json'))) {
        $briefDir = $env:PIPELINE_RUN_BRIEF_DIR
    }
    $command = Get-GateCommand $repoInfo.Entry $GateCommand $PSBoundParameters.ContainsKey('GateCommand') $briefDir
    if (-not (Test-GateEnabled $command)) {
        throw "no full gate for '$($repoInfo.Alias)': pass -GateCommand or set commands.fullGate in config\executors.json"
    }
    New-Item -ItemType Directory -Force -Path $RunDir | Out-Null
    if ($null -ne $repoInfo.Entry -and $null -ne $repoInfo.Entry.PSObject.Properties['heavyGate'] -and $repoInfo.Entry.heavyGate -eq $true) {
        $waitUntil = [datetime]::UtcNow.AddMinutes($HeavyGateWaitMinutes)
        $heavyLock = Wait-HeavyGateLock $LockDir (Join-Path $HubRoot '.heavy-gate') $RunDir $waitUntil -TryOnce:($HeavyGateWaitMinutes -eq 0)
        if ($null -eq $heavyLock -or -not $heavyLock.Acquired) {
            $owner = if ($null -ne $heavyLock -and $heavyLock.State.Status -eq 'busy') { $heavyLock.State.Owner }
            if ($owner) { Write-Output "heavy gate busy: another heavy-gate run holds the machine lock (run $($owner.runDir), pid $($owner.pid))" }
            else { Write-Output 'heavy gate busy: the lock wait expired' }
            exit 3
        }
        if ($heavyLock.State.Status -eq 'stale') { Write-Output "warning: stale heavy gate lock taken over: $($heavyLock.State.Path)" }
    }
    $result = Invoke-PostRunGate $command $repoInfo.Path $RunDir $TimeoutMinutes 'executor' $failurePattern $gateRetries
}
finally {
    try { if ($null -ne $heavyLock -and $heavyLock.Acquired) { Exit-RepoLock $heavyLock } }
    finally { if ($repoLock.Acquired) { Exit-RepoLock $repoLock } }
}
Write-Output "run-gate: exit $($result.exitCode) | timedOut $($result.timedOut) | $($result.durationSeconds)s | failures $(@($result.failures).Count) | $(Join-Path $RunDir 'gate.json')"
foreach ($line in $result.failures) { Write-Output "  $line" }
if ($result.timedOut) { exit 124 }
if ($null -eq $result.exitCode) { exit 1 }
exit $result.exitCode
