# Brief — {{alias}} — {{topic}} — {{date}}

## Goal and non-goals

Goal: <fill: bounded outcome>. Non-goals: <fill: excluded behavior>. Approved plan: {{plan}} tasks {{tasks}}. Approved spec: {{spec}}. Issue: {{issue}}.

## Done when

- <fill: observable acceptance result or command and count. For bugs, start with the red reproduction retained as a regression test>.
- <fill: reviewer check for scope, behavior, and a relevant counterexample>.

## Decision

<fill: chosen change with path, symbol and invariant, or bounded question with symptom, evidence, invariant and falsifying check. Cite approved sections>. Verify hypotheses before patching. Report material contradictions or scope/risk changes to main.

## Files

Target: `{{repo}}` ({{alias}}), branch `{{branch}}`. Instructions: {{instructions}}. Risk: {{risk}}. Executor: {{executor}}; effort `{{effort}}`.
Depends on: {{dependsOn}}.

May change: <fill: exact paths>.
Must not change: <fill: exact paths>. Unless named above, never edit secrets, `.env`, production configuration, lockfiles, dependencies, CI workflows, migrations, `.git` or instruction files (your edits, not product behavior).

## Known state

<fill: completed work and matching evidence, or none>. UI work names reusable style, theme and component files: <fill: paths, or none>. Remote CI: {{remoteCi}}. For multiple tasks, overwrite `<run dir>\progress.md` (at most 600 characters) after each task with completed work, stopping point, and next step.
{{repoNotes}}
## Verify

Targeted: `{{targetedTest}}`. Analyze: `{{analyze}}`. Full gate: {{fullGate}}. E2E: `{{e2e}}`. Regenerate: `{{regenerate}}`. Gate owner: {{gateOwner}}.
Long steps: {{longSteps}}.

Logs: `{{logDir}}`. Report each command with exit, count, and log. Do not rerun matching green evidence. CI owns its suites.

## Code economy

{{codeEconomy}}

## Return

Your final message is saved as `report.md` and must be the whole report. Finish independent work before reporting a blocker. {{commitPolicy}}

Fill this format directly. Start with STATUS. For routine work use one line per field or check, no recap.

{{reportTemplate}}
