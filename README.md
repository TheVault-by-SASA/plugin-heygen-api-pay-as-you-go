# HEYGEN byCLIENT 0.2.0

The portable Python runner supports Windows, macOS and Linux with Python 3.10+. Install dependencies with `python -m pip install -r requirements.txt`. The existing PowerShell commands and Windows encrypted client keys remain available.

## Universal client runner

Use `python scripts/heygen-client.py list` to discover endpoints and `contract --path /v3/models/avatars --method POST` to inspect the operation and referenced schemas. Each request requires `--client <slug>`. Set `HEYGEN_<UPPERCASE_CLIENT>_API_KEY` in the process environment, with hyphens replaced by underscores. Credentials stay outside the distributable. The portable runner uses these explicit client variables. Windows DPAPI keys remain usable through the PowerShell wrapper.

Prepare JSON in a file. Run `plan --client farallon --path /v3/models/avatars --method POST --body request.json` to validate it against the bundled contract. After approval, use `call` with the same arguments and `--confirm-spend`. Use `--params '{"video_id":"ID"}'` for path parameters, `--query` for query JSON, and `--output` for audio/binary responses. No automatic mutation retries occur. Supply `--idempotency-key` where the operation supports it. WebSocket sessions require a dedicated WebSocket client. Multipart uploads use the existing upload wrapper or the direct-upload API.

## Avatar 6

Quality `heygen-avatar-6` and Turbo `heygen-avatar-6-turbo` work with `POST /v3/models/avatars` using one reference image and/or one reference video plus speech audio. Poll `/v3/models/videos/{video_id}`. Script input first uses `/v3/models/audio/tts`. For saved avatar looks use `/v3/videos` and `engine.type`, then poll `/v3/videos/{video_id}`. Check the look's `supported_api_engines` first.

Resolution is `1080p` or `2k`. Model requests accept `motion_prompt` up to 1200 characters and `motion_expressiveness` values `default` or `less`. Application requests place expressiveness inside `engine`. Camera direction belongs in the motion prompt. `service_tier: fast` costs twice the standard rate. Reference videos need at least two seconds. Realistic human video references require the documented Enterprise access and consent.

PowerShell exposes `-Engine heygen-avatar-6`, `-MotionPrompt`, `-MotionExpressiveness`, `-ServiceTier`, and `-Resolution 2k`. Avatar 6 estimates require an explicit current `-RatePerMinute`; fast processing doubles the estimate.

## Voices and other capabilities

Use `/v3/models/audio/voices` for voice discovery, design and clones, `/v3/models/audio/tts` for speech, `/tts/stream` for streamed output, and `/v3/models/audio/sts` for speech conversion. Consult each operation's schema before constructing requests. Expressiveness boost is 0–1. Supported emotion tags in text override boost, except the pause tag. Clone similarity and adaptive image are clone-time controls. Speed, pitch and seed applicability depend on voice type.

The endpoint inventory covers video, image, audio, translation, lip-sync, Studio, templates, clipping, upscaling, podcasts, brands, workflows, assets, batches, webhooks and usage. Exact request and response contracts are in `contracts/openapi.json`. Model eligibility and billing remain account-dependent.

## Review upstream updates

- https://developers.heygen.com/llms.txt
- https://developers.heygen.com/openapi/external-api.json
- https://developers.heygen.com/docs/changelog.md
- https://developers.heygen.com/docs/models/avatar-6.md
- https://developers.heygen.com/docs/models/heygen-voice.md
- https://developers.heygen.com/docs/service-tier.md

`contracts/sources.json` records the review date, contract checksum and all guide links. Refresh into a temporary file, diff paths and schemas, review model and pricing changes, run regression checks, then version and package. Avoid silently replacing a released contract.

## Verification scope

Offline schema validation and client-isolation checks accompany this release. Paid rendering and account-specific access require a selected client and approved generation budget.


## Legacy Windows command reference

# HeyGen API Pay-As-You-Go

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
4. Voice note/audio, final script/text, prompt-to-video, new avatar look, or raw API job.
5. Avatar V, Avatar IV, Seedance/external b-roll, or combined workflow. Do not assume.
6. Price quote or mutation plan, then explicit confirmation before upload or generation.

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

# Plan a new avatar look from a base look and optional reference images
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-look-plan -Client "farallon" -Name "Farallon - Listing Look" -AvatarId "<base-look-id>" -Prompt "Same person, professional realtor, navy blazer, luxury kitchen background, warm natural light" -ReferenceImagePath "E:\path\reference.jpg"

# Create only after explicit user confirmation
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-look-create -Client "farallon" -Name "Farallon - Listing Look" -AvatarId "<base-look-id>" -Prompt "Same person, professional realtor, navy blazer, luxury kitchen background, warm natural light" -ReferenceImagePath "E:\path\reference.jpg" -ConfirmSpend
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-audio-create -Client "farallon" -FilePath "E:\path\voice.wav" -AvatarId "<avatar-id-or-clone-id>" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p -Wait -OutputPath "E:\path\video.mp4"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-text-create -Client "farallon" -Text "Script to speak" -AvatarId "<avatar-id-or-clone-id>" -VoiceId "<voice-id>" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p -Wait -OutputPath "E:\path\video.mp4"

# Get or download a generated video
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-get -Client "farallon" -VideoId "<video-id>"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-download -Client "farallon" -VideoId "<video-id>"
```

## Video Translation

The wrapper supports HeyGen v3 translation with voice cloning and lip-sync. A single request can target multiple languages; HeyGen returns one translation ID per language.

```powershell
# Read-only discovery
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-translation-languages -Client "farallon"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-translation-list -Client "farallon" -Limit 10

# Quote and plan without spending
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" price-translation -Client "farallon" -ExpectedSeconds 20 -OutputLanguage "Spanish (Spain)" -TranslationMode speed
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-translation-plan -Client "farallon" -VideoUrl "https://example.com/source.mp4" -OutputLanguage "Spanish (Spain)" -TranslationMode speed -ExpectedSeconds 20

# Billable creation only after explicit approval
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-translation-create -Client "farallon" -VideoUrl "https://example.com/source.mp4" -OutputLanguage "Spanish (Spain)" -TranslationMode speed -ExpectedSeconds 20 -IdempotencyKey "<key-from-plan>" -ConfirmSpend -Wait -OutputPath "E:\path\translated.mp4"

# Status and download
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-translation-get -Client "farallon" -VideoTranslationId "<translation-id>"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-translation-download -Client "farallon" -VideoTranslationId "<translation-id>" -OutputMedia video -OutputPath "E:\path\translated.mp4"
```

Published Pay-As-You-Go rates used by `price-translation` are USD 0.0333/second/language for Speed and USD 0.0667/second/language for Precision. Pass `-TranslationRatePerSecond` to override the local estimator if the account has different pricing. Final charges follow HeyGen's measured source duration and account pricing.

Use a public HTTPS URL with `-VideoUrl`, or upload the source first and use `-VideoAssetId`. For multiple target languages, use `-OutputDirectory`; `-OutputPath` is intentionally limited to a single target language. `-OutputMedia` can download `video`, `audio`, `srt`, or `vtt` when the corresponding output exists.

Use exact supported language names for both `-InputLanguage` and `-OutputLanguage` (for example, `Spanish` and `English`). Do not use ISO short codes such as `es`; verify accepted names with `video-translation-languages`.

## Safety Rule

Always quote price or show the mutation plan first, then wait for explicit confirmation before uploading assets, creating avatar looks, creating videos, or creating translations. This applies to voice-note/audio-based clone videos, text/script-based avatar generation, new look creation, prompt-to-video, and video translation.

## New Avatar Looks

HeyGen v3 supports creating a new look for an existing avatar by calling `POST /v3/avatars` with `type: "prompt"` and a base `avatar_id`. This plugin exposes that as:

- `avatar-look-plan`: previews the request without uploading local reference images or creating a look.
- `avatar-look-create`: uploads up to 3 reference images, creates the look, and requires `-ConfirmSpend`.
- `avatar-look-get`: checks a returned look ID.

Reference image options:

- `-ReferenceImagePath "E:\path\image.jpg"` for local images.
- `-ReferenceImageUrl "https://..."` for public image URLs.
- `-ReferenceImageAssetId "<asset-id>"` for previously uploaded HeyGen assets.

For identity consistency, use a base look ID as `-AvatarId`. If you only have an avatar group ID, list looks first and use the returned look ID.

## References

- HeyGen developer docs: https://developers.heygen.com/
- HeyGen CLI reference: https://github.com/heygen-com/heygen-cli
