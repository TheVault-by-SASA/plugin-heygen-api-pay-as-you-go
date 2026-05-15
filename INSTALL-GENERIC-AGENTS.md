# Install For Generic Agents

Install this plugin from GitHub and follow its README:
https://github.com/TheVault-by-SASA/plugin-heygen-api-pay-as-you-go

Use this prompt with another coding agent:

```text
Read https://github.com/TheVault-by-SASA/plugin-heygen-api-pay-as-you-go and install the HeyGen API Pay-As-You-Go plugin. Do not create, request, or commit API keys. Ask me for any client API keys only when setup requires them.
```

## What The Agent Should Use

- `skills/heygen-api-pay-as-you-go/SKILL.md` for behavior rules.
- `scripts/heygen-api.ps1` for local API calls.
- `.codex-plugin/plugin.json` if the target agent supports Codex-style plugins.
- `scripts/check-no-secrets.ps1` before publishing or sharing changes.

## Required User Inputs

The agent must ask one question at a time, starting with:

```text
Que cliente va a generar?
```

Then collect clone/avatar ID, voice ID if needed, input type, render pipeline, format, and confirmation after a price quote.

## Bring Your Own Key

No API keys are included. Each user/client must provide their own HeyGen API key and save it locally:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\scripts\heygen-api.ps1" save-key -Client "your-client" -Key "<your-heygen-api-key>"
```

Keep `.env`, media files, generated videos, and encrypted key files out of source control.
