# Contoso: Business Central extensions (BSC demo)

Blue Sky Consulting's pilot repository for **AL-Go for GitHub** with a Claude review step. Contoso is a fictional customer; this repo holds all of its apps and test apps.

| Folder | App |
| --- | --- |
| `Contoso Customizations/` | Main PTE: pallet-based freight for EU customers |
| `Contoso Customizations.Test/` | Tests for the main PTE |
| `Contoso Carrier Integration/` | Carrier booking, inbound status API, integration log |
| `Contoso Carrier Integration.Test/` | Tests, with mocked HTTP |

Open `Contoso.code-workspace` in VS Code. Customer context for Claude is in `CLAUDE.md`.

## Pipeline

- **AL-Go for GitHub** (PTE template) builds every pull request with CodeCop, UICop, PerTenantExtensionCop and ALCops, using `bsc.ruleset.json`, and runs the tests. Settings: `.AL-Go/settings.json`, `.github/AL-Go-Settings.json`.
- **BSC Claude review** (`.github/workflows/BSCClaudeReview.yaml`) reviews each pull request against BCQuality and BSC rules and fails on blocker or major findings. It's a custom workflow, so "Update AL-Go System Files" leaves it alone. AL-Go's own Copilot review is turned off (`CodeReviewAgent.enabled: false`).
- Deployment uses AL-Go's **Publish To Environment** workflow. A person chooses the sandbox every time.

## Branches and commits

Trunk-based: `feature/AB<id>-<slug>` off `main`, merged by squash through a PR with at least one approval. Commits: `AB#<id> <type>: <summary>`.

Built on the [AL-Go PTE template](https://github.com/microsoft/AL-Go-PTE).
