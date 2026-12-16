# Handoff

## Choose the executor

| Risk | Work | Codex (preferred) | Claude |
|---|---|---|---|
| LOW | Narrow leaf code, mechanical edits, docs or nonsensitive configuration. | `gpt-6.1-terra` medium | `claude-haiku-5-5` medium |
| MEDIUM | Substantive debugging, cross-component, public, UI, dependency or build work. | `gpt-6.2-sol` medium | `claude-sonnet-5-5` medium |
| HIGH | Security, privacy, auth, migration, deletion, release, infrastructure, concurrency, or broad toolchain work. | `gpt-6.2-sol` high | `claude-opus-5-5` high |

Defaults and overrides:
- Terra: screenshots, images, browser/app control, visual UI checks, up to MEDIUM.
- Sol: multi-file code and debugging.
- Astra (`gpt-6.3-astra` or `gpt-6.2-astra`): reserve for user requests, stalled fix loops, or hard redesigns. Fresh sessions default to `high` or accept `xhigh`. Justify Astra in Known state.
- Haiku: mechanical edits, renames, docs.
- Sonnet: UI and cross-component code.
- Opus: HIGH and after a failed fix loop.
- Effort: `medium` minimum; `high` for subtle logic or unclear causes; `xhigh` (explain) for hard debugging or concurrency.

Use Claude when requested or Codex unavailable/quota-capped. Resolve uncertain risk upward. User choice wins; retain session models. Retired-model resumes need fresh executors with `fix-<n>.md` in the same run directory. Network failures never prove exhaustion.

## Brief and launch

Cite post-launch files only from the run directory or repository.

Proven device or API facts name their observed effect; otherwise mark them unverified.

Codex lots forbid commits and pushes. Claude lots allow one assigned commit and forbid pushes.

Domain choices (preference kinds, categories, verdicts): quote spec line/path; never paraphrase.

Read-only audit lot: table and findings, then fix lots. UI lot: at most about ten roles or screens.

Shared-function or screen-default changes: Done when lists and runs caller tests and route e2e tests (grep).

Narrow checks or list exceptions for legitimate flags while preserving behaviour.

Each HIGH brief gets the read-only review (`cross-review.md`) before launch.

When a decision replaces a behaviour, change every brief, plan, and fix-brief passage that states it, Done when included; an addendum leaves it standing.

A lot that replaces code compares old and new output on the same real inputs from the producing program, not only hand-written samples.

Dependency-adoption/namespace briefs list companions: PublicAPI files, test-project usings, doc examples/generators, version-pinned test expectations.

Anchor decisions to path, symbol and invariant. Bound diagnosis with evidence and a falsifying check. Escalate material contradictions or risk changes.

Create `brief.md` with `new-brief.ps1`. Task caps: HIGH three, otherwise five. `briefWarnChars`: 6000. Include only needed paths or ranges. Name `Depends on:` (`none`) and `Long steps:` (>9 minutes, with commands). The brief embeds the report and Ponytail v5.3.3 summary (`7801d06`, re-pin `vendor\ponytail\SOURCE.md`).

```powershell
pwsh -NoProfile -File "<skill-base>\bin\new-brief.ps1" -Repo <alias|path> -Topic <topic> -Risk <LOW|MEDIUM|HIGH> [-Executor <codex|claude>] [-Model <m>] [-Plan <path> -Tasks <range> | -Spec <path>] [-Issue <n> [-IssueJson <path>]] [-GateCommand <cmd>] [-GateOwner <executor|launcher>]
pwsh -NoProfile -File "<skill-base>\bin\codex-run.ps1" -Repo <alias|path> -Brief <brief> [-Model <gpt-6.1-terra|gpt-6.2-sol|gpt-6.3-astra|gpt-6.2-astra>] [-ReasoningEffort|-Effort <medium|high|xhigh>] -TimeoutMinutes <n> -FullAccess
pwsh -NoProfile -File "<skill-base>\bin\codex-run.ps1" -Repo <alias|path> -Brief <request> -RunDir <dir> -ReadOnly [-Model <gpt-6.2-sol|gpt-6.3-astra|gpt-6.2-astra>] [-ReasoningEffort <high|xhigh>] [-Resume <id>] -TimeoutMinutes 30
pwsh -NoProfile -File "<skill-base>\bin\claude-run.ps1" -Repo <alias|path> -Brief <brief> [-Model <claude-haiku-5-5|claude-sonnet-5-5|claude-opus-5-5>] -Effort <medium|high|xhigh> -TimeoutMinutes <n> [-MaxBudgetUsd <n>]
```

Plan verifiable vertical slices. Wide refactors: expand → batch-migrate → contract. Keep a bug's red reproduction as a regression test. Confirm allowed files reach every file the behaviour passes through. Measure before setting numeric targets. Find changed-output assertions. Timeouts: LOW 30, MEDIUM 60, HIGH 90 minutes. Keep executor plus gate under 115 minutes (Claude Code's Bash stops background commands at two hours). In Bash use `run_in_background`, `timeout: 7200000`. Split longer work using `progress.md` and resume. UI reference screenshots: 360 px, 100% text, dark and light where available. Check text overflow at 130% by test without screenshots. Issue checklists prefill acceptance. `-DryRun` never calls `gh` (`-IssueJson` offline).

Codex launch/resume needs `-FullAccess` (Windows sandbox blocks NuGet, worktree Git, Docker). `-DryRun` previews arguments and lock status. Launchers grant `progress.md` access; multi-task reports mirror it in `Checkpoint:`.

Gate order: `-GateCommand`, `brief.gate.json` before registry `fullGate`. `-GateCommand none` skips even on resume. Gate timeout defaults to registry `gateTimeoutMinutes` or 20. `-SkipQuotaCheck` needs a provider reading. `-Resume <id>` inherits model/effort. Supply both originals for incomplete metadata. Conflicts exit 3. `-FixLoop <n>` requires resume. One loop, two max with stated high-assurance reasons (security, data, migration, release, concurrency). Prefer fresh briefs when context outweighs files.

For `gateOwner: "executor"` or `-GateOwner executor -GateCommand <cmd>` (p90 under 10 minutes), run `run-gate.ps1` once with the current run directory after edits and fix red. The launcher reads `brief.gate.json`, reuses untimed green/red `gate.json` matching command, cwd and fingerprint (`reused: true`), or reruns and retains `gate.executor.json`. Missing reports yield `STATUS: failed`, `reportSynthesized: true`. A target under `~/.claude` goes to a Codex executor because headless Claude refuses edits there as sensitive files. Skip Git for non-Git targets.

Retries select extracted failing files only; pathless failures, multi-command arrays and non-runner commands retain first results.

`fullGate` arrays run in order. `heavyGate: true` queues gate execution within 115 minutes including retries. Exit 6 defers the gate. Replay with `run-gate.ps1` using the same lock directory and explicit command. Verify `gate.json` and preserve `meta.json`. Use literal launch paths for the cockpit guard.

Follow SKILL.md's parallel rule; a busy path returns exit 3.

## Guard facts

Claude autocompact 400k tokens, resume guard 150k. Codex autocompact 200k (window ~258k). Quota caps default to 85. Explicit `-QuotaCapPercent` wins, then `quotaCapPercentResume` on resume, then `quotaCapPercent`. Claude counts own-model and unscoped windows. Fable never blocks Claude models. Codex counts all windows. Missing codeburn warns and skips. Unreadable quota blocks Claude (4). Codex advises. Exits include 0 success, 1 execution/report failure, 2 Claude authentication, 3 lock/mechanical/resume refusal, 4 quota refusal, 5 launcher gate failure, 6 deferred gate, 75 Codex preflight/sandbox, 124 deadline.
