# PartyPick port lab

Disposable public experiment. Only synthetic, platform-independent nickname search logic is included. No account data, app sources or credentials.

The source is a Kotlin function. A local Codex worker reads a successful merge receipt from GitHub Actions and proposes the Swift equivalent. The worker can only publish one Swift file through the GitHub Contents API. GitHub Actions opens a port PR and runs both implementations on Ubuntu against the same cases. A deliberate fault on the first attempt exercises CI repair. A synthetic GitHub review exercises a second repair. The port PR is reserved for human acceptance.

This tests pure Kotlin/JVM and Foundation Swift on Linux. It does not exercise Android SDK, Xcode, UI, emulators or Maestro.

## Evidence

| Step | Result |
|---|---|
| [Kotlin source PR #1](https://github.com/arifruette/partypick-port-lab/pull/1) | [8 cases passed](https://github.com/arifruette/partypick-port-lab/actions/runs/51984288217) and the PR was squash-merged |
| [Merge event](https://github.com/arifruette/partypick-port-lab/actions/runs/51984345937) | The request artifact captured the merged SHA, source, contract, Swift harness and fixtures |
| [Swift port PR #2](https://github.com/arifruette/partypick-port-lab/pull/2) | The local harness deliberately inserted a faulty early return after generation |
| [First joint CI](https://github.com/arifruette/partypick-port-lab/actions/runs/51984501701) | 15 of 16 passed. Swift returned an empty list for fox |
| [Automatic repair](https://github.com/arifruette/partypick-port-lab/actions/runs/51984617840) | 16 of 16 passed |
| [Synthetic review](https://github.com/arifruette/partypick-port-lab/pull/2#pullrequestreview-6516118353) | [Collected](https://github.com/arifruette/partypick-port-lab/actions/runs/51984711650) a summary and an inline request from the owner on a bot-authored PR |
| [Review revision](https://github.com/arifruette/partypick-port-lab/actions/runs/51984767632) | Both suggestions applied, 16 of 16 passed. No independent human approval |
| [Regression replay](https://github.com/arifruette/partypick-port-lab/actions/runs/51985013871) | Recovered the original inline location after the code moved and retested the final Swift file |

## Execution boundary

The GitHub workflow emits a short-lived artifact. A **local** PowerShell 7 process polls GitHub, passes JSON to a signed-in Codex CLI in read-only mode, and publishes only `ios/Search.swift` via the Contents API using the local Git Credential Manager identity. No credentials are committed. A separate Actions job with PR write access opens the PR. The lab repository allows Actions to create PRs. CI runs on **push** to the port branch, so it is independent of permission to launch pull request workflows created by the Actions token.

This is a record of one experiment, scoped to this repository, owner, PR #1 and PP-42. The first run used explicit worker starts for generation and review. The CI repair loop ran without intervention. The bounded watcher was added afterwards and tested for idle behavior. Running it now will not replay an old review for a different SHA.

- `lab/watch.ps1 -Once` checks current work once. Without that switch it polls every 15 seconds for up to 10 minutes by default.
- `lab/worker.ps1 -Mode start -InjectFault` is the original test path for a fresh branch. Without the switch no regression is injected. The worker refuses to overwrite an existing port.
- `-Mode repair` reads CI feedback and `-Mode review` reads an owner review for the current SHA. Each edit causes new joint CI. At most three fixes are allowed on this lab branch.
- Use **Actions → Replay synthetic feedback → Run workflow** to retest the recorded review and fixed code without starting Codex, changing branches or posting reviews.

## Known limits

Only a single trusted reviewer, feature, direction and target file are supported. The agent consumes structured feedback as untrusted data. A text filter alone cannot prove generated code safe. Compile only on isolated runners with no secrets. A production worker needs durable deduplication, separate scoped app credentials, trusted reviewer checks, atomic branch updates and mandatory review protection. Never connect a public PR directly to a privileged local runner.

The original branch creation triggered a job before Swift existed. A later filter excludes this event for this two-step branch creation strategy. A branch whose first push already includes the implementation would need a different filter. The first PR opened by the Actions token also generated a pending redundant workflow. Source PR checks now filter by source paths. The actual contract check runs on port pushes. Old workflow runs remain in the history.
