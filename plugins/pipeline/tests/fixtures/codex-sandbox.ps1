$report = $args[[Array]::IndexOf($args, '-o') + 1]
$case = $env:PIPELINE_TEST_SANDBOX_CASE
$errorLine = '2026-01-02T03:04:05Z ERROR codex_core::tools::router: error=exec_command failed: CreateProcess { message: "Rejected(\"Failed to create unified exec process: CreateProcessW failed for pwsh.exe -Command Write-Output fixture\")" }'
if ($case -eq 'provisioning') {
    $errorLine = '2026-01-02T03:04:05Z ERROR codex_core::tools::router: Failed to create unified exec process: the provisioning service failed'
}
[Console]::Error.WriteLine($errorLine)
if ($case -eq 'setup') {
    [Console]::Error.WriteLine('2026-01-02T03:04:05Z ERROR codex_core::tools::router: orchestrator_helper_launch_failed: sandbox setup did not start')
}
if ($case -eq 'repeated') { [Console]::Error.WriteLine($errorLine) }
if ($case -notin 'missing', 'stale') {
    $status = if ($case -eq 'failed') { 'failed' } else { 'ready_for_review' }
    Set-Content -LiteralPath $report -Value "STATUS: $status"
}
exit 0
