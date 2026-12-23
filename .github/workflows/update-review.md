---
description: Say whether a Dependabot update could affect this platform.
on:
  pull_request:
    types: [opened, reopened]
  bots: ["dependabot[bot]"]
if: vars.AGENTS_ENABLED == 'true' && github.event.pull_request.user.login == 'dependabot[bot]'
permissions:
  contents: read
  pull-requests: read
engine: copilot
timeout-minutes: 15
inlined-imports: true
imports:
  - DevOpsDerek/workflows/.github/workflows/shared/agentic/update-review.md@4129127596b5214154445017f398f0bae96ff173
tools:
  github:
    toolsets: [repos, pull_requests]
    allowed: [get_file_contents, pull_request_read]
---

Follow the imported update-review instructions for this pull request.

Most updates here are Terraform providers and GitHub Actions. For the azurerm
provider, look for changed defaults and for arguments that now force a resource to
be replaced, and check them against `modules/`. Its major versions are held back on
purpose, and are upgraded by hand.
