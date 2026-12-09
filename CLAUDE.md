# Contoso: customer context for Claude

> Owner: the Contoso consultant. This file describes the customer; BSC's coding rules come from the **bsc-al** plugin and BCQuality, not from here.
> **Demo repo.** Contoso is a fictional customer. There is no real customer code or data in this repository.

## Business overview

Contoso is a fictional distributor of packaged goods, used for BSC's AL-Go and Claude pilot. It sells to retailers in Canada and in the EU and ships EU orders on pallets through one contracted carrier. Contoso charges EU customers freight per started pallet and wants shipments booked with the carrier and tracked from Business Central.

## Apps in this repo

| App | Purpose | IDs |
| --- | --- | --- |
| Contoso Customizations | Main PTE: pallet-based freight for EU customers | 75000–75999 |
| Contoso Customizations.Test | Tests | 76000–76499 |
| Contoso Carrier Integration | Carrier booking (outbound), status updates (inbound API + staging + job queue), integration log | 76500–77499 |
| Contoso Carrier Integration.Test | Tests, with mocked HTTP | 77500–78000 |

Dependencies: Carrier Integration → Customizations. Never the other way round.

## Glossary

| Term | Meaning at Contoso | Use in code and captions |
| --- | --- | --- |
| Freight zone | Where a customer's goods go: EU or Non-EU (blank = not set) | `Freight Zone` |
| Pallet | A shipping unit holding a fixed number of base units, set in Freight Setup | `Pallet`, `No. of Pallets` |
| Freight entry | One record per posted sales shipment with the pallet freight charged | `Freight Entry` |
| Carrier reference | The carrier's booking ID for a freight entry | `Carrier Reference` |
| Status update | A shipment status the carrier sends to BC (InTransit, Delivered, …) | `Carrier Status` |

## Installed ISV apps

None.

## Known standard overrides

None. Any `IsHandled` subscriber or posting change goes in `docs/standard-overrides.md` in the same PR.

## Environments

| Environment | Type | Use |
| --- | --- | --- |
| BlueSky BC online sandbox | Sandbox, BC 29.1 (CA) | Demo deployment through AL-Go. **Mohsin names the exact environment before every deploy.** |

There is no production environment for Contoso. Never deploy anywhere without being told which sandbox.

## Contacts

| Role | Who |
| --- | --- |
| Tech lead, security reviewer, BCQuality Custom-layer owner | Mohsin Abbas |
| Consultant | Mohsin Abbas (demo) |

## Work items and branches

- Work items live in Azure DevOps. Branches: `feature/AB<id>-<slug>`; commits: `AB#<id> <type>: <summary>`.
- Demo work item: **AB#5478**.

## Local developer setup

- `.mcp.json` starts the **AL MCP server** (`altool launchmcpserver`) for all four projects. `altool` ships with the AL Language extension (17.0+); add its folder to `PATH`.
- The **Azure DevOps MCP server** needs `BSC_ADO_ORG` and `BSC_ADO_PROJECT` set as environment variables and `az login`. No secrets go in this repo.
- The **Business Central MCP server** is configured per sandbox from the BC web client. Keep its connection in your user-level Claude config, not in this repo.
- Analyzers: CodeCop, UICop and PerTenantExtensionCop run locally from the workspace settings. ALCops (the maintained successor of LinterCop) runs in the AL-Go build; `.AL-Go/PipelineInitialize.ps1` downloads it.
