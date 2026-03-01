---
name: github-workflow-automation
description: Automate GitHub workflows with AI assistance. Includes PR reviews, issue triage, CI/CD integration, and Git operations. Use when automating GitHub workflows, setting up PR review automation, creating GitHub Actions, or triaging issues.
---

# GitHub Workflow Automation

Practical GitHub Actions patterns for CI/CD, PR automation, issue management, and Git operations.

## Core Capabilities

- PR review automation
- Issue triage and labeling
- CI/CD pipeline design
- Smart test selection
- Branch and release management
- Git operations (rebase, cherry-pick, cleanup)

## Workflow Design Principles

- Use path filters to skip unnecessary runs
- Cache dependencies aggressively
- Separate concerns into reusable workflows
- Define timeouts on all jobs
- Use `environment:` for production deployments
- Always set minimum permissions per job
- Use `concurrency:` to cancel stale runs

## Key Patterns

### PR Automation

- Get diff with `git diff origin/${{ github.base_ref }}...HEAD`
- Filter to relevant file types before AI analysis
- Use `pull-requests: write` permission only when needed
- Post reviews as comments, not blocking reviews unless intentional
- Use `actions/github-script` for API calls

### Issue Triage

- Classify: bug / feature / question / docs / other
- Auto-label based on content analysis
- Request repro steps if bug has none
- Use `stale` action for inactive issue cleanup

### CI/CD

- Smart test selection based on changed file paths
- Matrix builds for parallel execution
- Path-based job skipping (`paths:` filter)
- Separate lint / test / build / deploy jobs
- Use `needs:` to define dependencies
- Gate deployments on all checks passing

### Security

- Store all secrets in GitHub Secrets
- Use OIDC instead of long-lived credentials where possible
- Set `permissions:` at job level, not workflow level
- Pin action versions to commit SHA for security-sensitive workflows
- Never log secrets or sensitive env vars

### Branch Management

- Auto-rebase via `/rebase` comment trigger
- Weekly stale branch detection (30+ days inactive)
- Protect `main` with required reviews + status checks
- Use `CODEOWNERS` for automatic review assignment

## Workflow Checklist

**Structure:**

- [ ] `permissions:` set at job level with minimum required
- [ ] `timeout-minutes:` set on all jobs
- [ ] `concurrency:` configured to cancel stale runs
- [ ] Path filters to skip irrelevant runs
- [ ] Dependencies cached

**CI:**

- [ ] Lint runs before tests
- [ ] Matrix builds where applicable
- [ ] Test results uploaded as artifacts
- [ ] Coverage reports posted to PR

**Deployment:**

- [ ] Deploys only on `main` branch
- [ ] Uses `environment:` with protection rules
- [ ] Rollback procedure documented
- [ ] Notifications on failure

**Security:**

- [ ] No hardcoded secrets
- [ ] OIDC used for cloud providers
- [ ] Action versions pinned
- [ ] Minimal permissions per job

## Common Issues

| Issue                       | Fix                               |
| --------------------------- | --------------------------------- |
| Workflow runs on every push | Add `paths:` filter               |
| Slow builds                 | Cache deps, parallelize jobs      |
| Race conditions on deploys  | Add `concurrency:` group          |
| Stale PR approvals          | Enable `dismiss-stale-reviews`    |
| Secrets exposed in logs     | Mask with `::add-mask::`          |
| Flaky tests blocking merge  | Separate flaky tests, retry logic |

## Useful gh CLI Commands

```bash
gh pr list --state open
gh pr checks <number>
gh run list --workflow ci.yml
gh run view <id> --log-failed
gh secret set API_KEY
gh workflow enable <workflow>
```
