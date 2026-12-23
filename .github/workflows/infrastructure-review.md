---
description: Explain what a Terraform change would do to a platform that is already running.
on:
  pull_request:
    types: [opened, synchronize, ready_for_review]
    paths:
      - "**/*.tf"
      - "examples/**"
if: vars.AGENTS_ENABLED == 'true' && github.event.pull_request.draft == false
permissions:
  contents: read
  pull-requests: read
engine: copilot
timeout-minutes: 15
inlined-imports: true
imports:
  - DevOpsDerek/workflows/.github/workflows/shared/agentic/infrastructure-review.md@4129127596b5214154445017f398f0bae96ff173
tools:
  github:
    toolsets: [repos, pull_requests]
    allowed: [get_file_contents, pull_request_read]
---

Follow the imported infrastructure-review instructions for this pull request.

This repository builds a network, an AKS cluster, a key vault, logging and
subscription policies. Give these the most attention:

- **AKS and network arguments that force a new cluster.** Everything running on it
  would be lost. Name the argument.
- **Governance policies.** They apply to the whole subscription, including other
  projects, and only report by default. Say so if a change would start blocking.
- **Secure defaults.** `docs/adr/0003-aks-baseline.md` explains why each was chosen.
  If a change weakens one, quote the reason it was there.
- **Tests.** Say if a test named `rejects_...` was removed or made easier to pass.
