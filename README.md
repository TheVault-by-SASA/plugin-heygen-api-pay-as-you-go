# HeyGen API Pay-As-You-Go

Install this Codex plugin from GitHub and follow its README:
https://github.com/TheVault-by-SASA/plugin-heygen-api-pay-as-you-go

## Creator Copy

```text
Install this Codex plugin from GitHub and follow its README:
https://github.com/TheVault-by-SASA/plugin-heygen-api-pay-as-you-go
```

Local Codex plugin for HeyGen Direct API usage. This path uses a HeyGen API key and bills against each client's HeyGen API Pay-As-You-Go wallet, not the OAuth MCP/web-plan credit pool.

Keep the official HeyGen OAuth plugin connected to the SASA account for normal use. Use this plugin when a specific client must pay from their own HeyGen API account.

## Required Intake

The assistant must ask first:

```text
Que cliente va a generar?
```

Then proceed one question at a time:

1. Client.
2. Clone/avatar ID. If the user does not remember, list private avatars and looks for that client.
3. Voice ID only when needed and not saved as the client's default.
4. Voice note/audio, final script/text, prompt-to-video, or raw API job.
5. Avatar V, Avatar IV, Seedance/external b-roll, or combined workflow. Do not assume.
6. Price quote, then explicit confirmation before upload or generation.

## Credential Storage

For client work, the plugin uses per-client credentials. Save a client's key with:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" save-key -Client "farallon" -Key "<api-key>"
```

Per-client encrypted keys live under:

`%USERPROFILE%\.heygen\clients\<client-slug>.key`

The plugin also reads project-local `.env` files while walking up from the current folder:

```env
HEYGEN_CLIENT=farallon
HEYGEN_API_KEY=...
HEYGEN_AVATAR_ID=...
HEYGEN_VOICE_ID=...
HEYGEN_STYLE_ID=...
```

For client work, include `HEYGEN_CLIENT` in `.env`; the wrapper will not use a project `.env` API key for a different `-Client`.

Non-secret defaults can be stored in `heygen.client.json`:

```json
{
  "client": "farallon",
  "avatar_id": "avatar_or_clone_id",
  "voice_id": "default_voice_id",
  "style_id": ""
}
```

Encrypted key files are bound to the current Windows user via PowerShell DPAPI. Do not commit or publish `.env` files or encrypted key files.

## Wrapper

Run commands through:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" me -Client "farallon"
```

Common commands:

```powershell
# Check account and API wallet
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" client-show -Client "farallon"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" me -Client "farallon"

# Estimate cost before spending
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" price-audio -Client "farallon" -FilePath "E:\path\voice.wav" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" price-text -Client "farallon" -Text "Script to speak" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p

# Find avatar/clone IDs or voice IDs when the user does not remember them
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatars-list -Client "farallon" -Ownership private -Limit 20
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-looks-list -Client "farallon" -GroupId "<group-id>" -Limit 20
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" voices-list -Client "farallon" -VoiceType private -Limit 20

# Create only after explicit user confirmation
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-audio-create -Client "farallon" -FilePath "E:\path\voice.wav" -AvatarId "<avatar-id-or-clone-id>" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p -Wait -OutputPath "E:\path\video.mp4"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-text-create -Client "farallon" -Text "Script to speak" -AvatarId "<avatar-id-or-clone-id>" -VoiceId "<voice-id>" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p -Wait -OutputPath "E:\path\video.mp4"

# Get or download a generated video
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-get -Client "farallon" -VideoId "<video-id>"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-download -Client "farallon" -VideoId "<video-id>"
```

## Safety Rule

Always quote price and configuration first, then wait for explicit confirmation before uploading assets or creating videos. This applies to voice-note/audio-based clone videos, text/script-based avatar generation, and prompt-to-video.

## References

- HeyGen developer docs: https://developers.heygen.com/
- HeyGen CLI reference: https://github.com/heygen-com/heygen-cli
