# PartyPick port lab

Disposable public experiment. Only synthetic, platform-independent nickname search logic is included. No account data, app sources or credentials.

The source is a Kotlin function. A local Codex worker reads a successful merge receipt from GitHub Actions and proposes the Swift equivalent. The worker can only publish one Swift file through the GitHub Contents API. GitHub Actions opens a port PR and runs both implementations on Ubuntu against the same cases. A deliberate fault on the first attempt exercises CI repair. A synthetic GitHub review exercises a second repair. The port PR is reserved for human acceptance.

This is a compiler and behavior test, not Android or iOS device CI. See lab notes for limitations.
