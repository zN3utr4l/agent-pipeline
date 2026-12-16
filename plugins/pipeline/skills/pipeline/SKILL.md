---
name: pipeline
description: >-
  Use when orchestrating work in a repository. Orchestrator-only: it does not apply when an executor brief is already assigned.
---

# Pipeline

Main owns scope, authorization, review and finish. Requests and approved artifacts authorize work. Clarify only material ambiguity. Each executor implements one brief.

## Routes

Choose the furthest proven state. Do not repeat approved work.

| Route | Action |
|---|---|
| raw | Classify a spike, bounded task, or architectural task; plan only what is missing. An issue number or URL counts as the request. |
| approved-design-spec | Brief bounded work; plan architectural work. |
| approved-plan | Prepare the brief and launch. |
| review-only | Reconstruct scope and review completed work. |
| fix-loop-finish | Continue the correction or authorized finish. |
| second-opinion | After a second failed fix loop or unexplained blocker, get one read-only review (`references/cross-review.md`), then brief the fix. Fresh session, never the failing executor's. |
| retro | Read `references/retro.md`; turn run evidence into prevention. |

## References

| Need | Read |
|---|---|
| Brief, model, launcher, guards, and evidence | `references/handoff.md` |
| Read-only brief review and second opinion | `references/cross-review.md` |
| Complete diff and review findings | `references/review-checklist.md` |
| Publication, checkpoints, and accounting | `references/delivery-economy.md` |
| Worktree setup or removal and when a shell command misbehaves | `references/environment.md` |
| Performance work | `references/performance.md` |
| Retrospective and cross-run scan | `references/retro.md` |
| GitHub issues | `references/tracker.md` |
| Manual Claude launcher fallback | `templates/manual-opus-handoff.md` |

## Orchestrator discipline

Commands: skill directory. State: `PIPELINE_HOME` (default `~/.pipeline`). Setup: README.

Use absolute paths and `git -C`; never `cd`, which reloads instruction files.

Name each repository. Launch eligible lots, even a single lot. Run up to four executors total with at most two heavy lots (HIGH, migrations or long gates). Parallel lots need `Depends on: none` and disjoint files in separate repositories or orchestrator-created Git worktrees. Prefer different providers. Serialize shared files. Same path exits 3. `heavyGate` queues only gates. Prepare with `new-brief.ps1` and launch through `codex-run.ps1` or `claude-run.ps1`. Read `meta.json` and `report.md` without polling or opening transcripts.

Before dispatch, read the request, approved artifacts, existing evidence, applicable Git status/log and relevant code only.

- Decided change: name path, symbol and invariant or cite approved sections.
- Bounded bug: give symptoms, evidence, boundaries and a falsifying check. One executor diagnoses, fixes and verifies.
- Architecture or material risk: main sets constraints before delegating. Check hypotheses before patching.

Run new or changed tests red then green. Build touched projects once. Leave CI suites to CI. Scope `brief.gate.json` to relevant checks CI skips. Fix loops rerun affected checks only. Reuse matching green evidence.

Use preferred Claude `claude-opus-5-5` or `claude-fable-5-2`, or rare Codex `gpt-6.3-astra`, at `high` for the orchestrator. Use `xhigh` only on request or after `high` planning failed.

Finish with one branch and PR per repository per request. Push later reviewed lots there. Separate unrelated scope or follow user direction. Watch CI when requested or required. At finish, run a retro after a fix loop, red gate, or non-zero exit.

Before GitHub writes, use the longest root prefix of the main checkout in `PIPELINE_HOME\config\executors.json` (`defaults.githubAccounts`). If set, check `gh api user --jq .login`. Preserve Git/CLI authentication. Switch only on mismatch. Never fetch tokens manually.
