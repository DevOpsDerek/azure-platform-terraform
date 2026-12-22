# ADR 0003: AKS baseline

- **Status:** accepted
- **Date:** 2026-12-22
- **Replaces:** [ADR 0001](0001-aks-reference-unresolved-decisions.md), which listed these as open questions

## Context

The first version of the cluster worked on paper but left its main choices open. It had no network policy, used shared admin credentials, had a fixed number of nodes, and ran a Kubernetes version that left standard support in March 2026.

This is a reference that one person can run in a personal subscription. The choices below favour strong defaults that cost little, and say where a business should choose differently.

## Decisions

| Question | Decision | Why | When to choose differently |
| --- | --- | --- | --- |
| **Who can reach the API?** | Public address, limited to named ranges. Entra ID sign-in only | A private cluster also needs a VPN or bastion and private build agents | Use a private cluster when you already have a private network |
| **Pod networking** | Azure CNI Overlay with Cilium | Pods do not use up network addresses, and NetworkPolicy is enforced | Use pod subnets if other systems must reach pods directly |
| **Workload access to Azure** | Workload identity | No passwords or keys stored in the cluster | No reason to |
| **Cluster rules** | The Azure Policy add-on, plus a small set of subscription policies | One place to report on both | Add a standard such as CIS when you must prove compliance |
| **Terraform state** | One state per environment | Easy to follow at this size | Split out the network when another team owns it |
| **Upgrades** | Automatic patches, early on Sundays | An unpatched cluster is the bigger risk | Test in another environment first if downtime is costly |
| **Nodes** | A small system pool, plus an application pool that scales to zero | Applications cannot starve cluster components, and idle costs stay low | Raise the minimum when a cold start is too slow |

## Consequences

- The Free tier has no uptime guarantee. Set `sku_tier = "Standard"` for production.
- The first application takes a few minutes to start while a node is added.
- Kubernetes minor versions still need a person: each is supported for about a year.
- Changing the network plugin or data plane later means replacing the cluster, so those two choices matter most.
- None of this has been applied to a live subscription yet. The tests check the design, not Azure's response to it.
