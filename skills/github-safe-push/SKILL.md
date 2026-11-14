---
name: github-safe-push
description: Prepare a repository for a safe GitHub push by reading GitHub Actions workflows, running matching local install/lint/test/build checks, fixing failures, committing scoped changes, pushing, and verifying GitHub Actions runs are green. Use when the user asks to push safely, avoid CI failures, prepare code for GitHub, run local CI before commit/push, or watch GitHub Actions after pushing.
---

# GitHub Safe Push

Use this skill to avoid pushing code that fails CI. Treat the repository's actual `.github/workflows` files as the source of truth.

## Core Workflow

1. Inspect repo state first.
   - Run compact status and branch checks.
   - Identify pre-existing dirty files and keep them out of the commit unless they are in scope.
   - If the repo has project instructions requiring wrappers such as `rtk`, follow them.

2. Read `.github/workflows`.
   - List workflow files.
   - Read every workflow that can trigger for the target branch and changed paths.
   - Extract exact install, lint, dependency, test, build, seed, service, and health-check commands.
   - Do not infer commands from `package.json` when the workflow says something else.

3. Reproduce CI locally.
   - Run the workflow install command first, usually `npm ci`, `pnpm install --frozen-lockfile`, `pip install`, etc.
   - Run lint/type/dependency checks exactly as the workflow does.
   - Run test/build commands exactly as the workflow does.
   - If the workflow starts services, reproduce the service setup locally when feasible and note any environment differences.

4. Fix failures before push.
   - Diagnose the first failing command from its concrete error.
   - Make the smallest code or test change that addresses the failure.
   - Re-run the failed command, then re-run the full relevant workflow command set.
   - For native dependency failures on Windows, try package rebuilds before changing source code, for example `npm rebuild bcrypt` or `npm rebuild sharp` when the error names those packages.

5. Stage selectively.
   - Review `git status --short` and `git diff`.
   - Stage only files that belong to the intended change.
   - Leave unrelated modified or untracked files alone.
   - If GitNexus is configured in the repo, run staged change detection before commit and report the risk/scope.

6. Commit.
   - Use a concise conventional commit message when the repo has no stronger convention.
   - If a commit already exists and only needs pushing, do not create an empty or duplicate commit.

7. Push and verify GitHub Actions.
   - Push the current branch to the intended remote.
   - Use GitHub CLI or the available GitHub connector to list the newest workflow run for the pushed branch/SHA.
   - Watch until the run reaches a final conclusion.
   - Success means every relevant job has a successful conclusion. A workflow still `in_progress` is not green yet.
   - If a job fails, inspect the failing job log, fix the issue, rerun local checks, commit, push again, and watch the new run.

## GitHub Actions Verification Notes

GitHub Actions creates a workflow run for an event, and each job in that run has its own status and conclusion. Treat the final run as safe only when the workflow conclusion is successful and all relevant jobs show success.

Useful commands when `gh` is available:

```powershell
gh run list --branch <branch> --limit 5
gh run view <run-id> --json status,conclusion,jobs,workflowName,headBranch,headSha
gh run watch <run-id> --exit-status
```

If project policy requires `rtk`, prefix those commands:

```powershell
rtk gh run list --branch <branch> --limit 5
rtk gh run watch <run-id> --exit-status
```

## Repository-specific requirements

Read the target repository's `AGENTS.md`, canonical contributor/agent entrypoints, and current workflows before selecting commands. Resolve required bootstrap, impact analysis, services, fixtures, and environment safeguards there. Do not copy remembered project commands into a global default or relax repository-required gates. Preserve existing authorization boundaries for staging, committing, pushing, and external service access.

## Reporting

In the final response, include:

- Commit hash and pushed branch.
- Local checks run and whether each passed.
- GitHub Actions run ID or URL and final conclusion.
- Any unrelated dirty files left untouched.
- Any checks that could not be run, with the concrete reason.
