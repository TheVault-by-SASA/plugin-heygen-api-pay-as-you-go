---
name: heygen-api-pay-as-you-go
description: Use HeyGen Direct API Pay-As-You-Go from Codex through API-key authenticated local scripts. Use when the user wants per-client HeyGen API wallet billing, prompt-to-video generation, voice-note-to-avatar video generation, avatar/image video generation, video translation, video polling, downloading, listing avatars/voices/styles, or checking API balance outside the OAuth HeyGen MCP plugin.
---

# HeyGen API Pay-As-You-Go

Use this skill for HeyGen Direct API work where charges should come from a client's API dashboard wallet/balance. Do not use the OAuth HeyGen MCP plugin when the user specifically asks for API Pay-As-You-Go billing, client-specific billing, or this SASA Pay-As-You-Go plugin.

## Required First Question

Always ask this first, before discovery, listing avatars, checking balance, quoting, uploading, or generating:

```text
Que cliente va a generar?
```

Do not assume the client from the folder, from past conversation, or from a global key. After the user answers, use `-Client <client>` on every wrapper command. If the client has a local `heygen.client.json`, run `client-show -Client <client>` to see saved defaults without exposing secrets.

Ask one question at a time. Do not send a batch form. The required order is:

1. Client.
2. Clone/avatar ID or base look ID. Ask for the `avatar_id` / clone ID. For creating a new look, use a base look ID when available; if the user does not remember, offer to list the client's avatars and looks.
3. Voice ID, only when needed. If the client's default voice is saved, use it after confirming. If missing or the user wants another voice, ask for the voice ID or list voices.
4. Input type: voice note/audio file, final script/text, prompt-to-video, or raw API body.
5. Pipeline/render choice: Avatar V, Avatar IV, Seedance/external b-roll, or a combined workflow. Never assume Avatar V or Seedance.
6. Aspect ratio, resolution, target duration/output path as needed.
7. Quote price and ask for explicit confirmation before any upload or generation.

If the user provides a voice note and wants the clone/avatar to speak it, use the audio workflow. Do not ask for a script unless they explicitly want text rewritten.

If the user says "no me acuerdo del ID", use read-only discovery:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatars-list -Client "<client>" -Ownership private -Limit 20
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-looks-list -Client "<client>" -GroupId "<group-id>" -Limit 20
```

For voice lookup:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" voices-list -Client "<client>" -VoiceType private -Limit 20
```

## Billing Model

- Direct API uses an API key in the `x-api-key` header.
- Direct API charges the HeyGen API wallet / Pay-As-You-Go balance.
- OAuth MCP usage is separate and charges the web plan premium credit pool.
- Published/current observed baseline for Digital Twin 1080p video is about USD 4.00 per generated minute, billed by generated seconds. Treat this as the default quote rate unless HeyGen docs or a user-provided rate says otherwise.
- Avatar V may be selected with `engine.type = "avatar_v"` when the avatar look supports it. If HeyGen later publishes a distinct Avatar V rate, use that rate in the quote.
- Video Translation Speed is currently USD 0.0333 per source second per target language. Precision is USD 0.0667 per source second per target language. Re-check official pricing when a quote is high-value or the published rate may have changed.

## Mandatory Price And Confirmation Gate

Before any paid generation work, always give the user a price quote and ask for explicit confirmation. This applies to both text-based and audio-based generation.

Do not call these commands until after the user confirms the quoted price and configuration:

- `asset-create`
- `avatar-look-create`
- `avatar-audio-create`
- `avatar-text-create`
- `video-create`
- `video-agent-create`
- `video-translation-create`
- any `raw` command that creates, translates, lip-syncs, synthesizes speech, or otherwise spends API wallet balance

Allowed before confirmation:

- `me`
- `price-audio`
- `price-text`
- `price-duration`
- `price-translation`
- read-only discovery commands such as `avatars-list`, `avatar-looks-list`, `voices-list`, `styles-list`, `video-get`, and `video-list`
- `avatar-look-plan`, which builds the request preview without uploading reference images or creating a look
- `video-translation-plan`, `video-translation-languages`, `video-translation-get`, and `video-translation-list`

Quote format should include:

- input type: audio, text/script, prompt-to-video, or known duration
- avatar or generation mode
- engine, such as `avatar_v` or `avatar_iv`
- aspect ratio and resolution
- duration basis
- estimated cost
- wallet balance when available
- the exact confirmation requested before spending

Use direct language, for example:

```text
Estimated cost: $2.57 for 38.5 seconds at $4/min.
Configuration: avatar a22..., Avatar V, 16:9, 1080p, audio-based lip-sync.
Current wallet: $15.00.
Reply "confirm" and I will generate it.
```

## Credential Handling

- Never print, paste, or store the plaintext API key in plugin files.
- Prefer per-client credentials over global credentials.
- Use `save-key -Client <client>` to save a Windows-user encrypted key for that client.
- The wrapper also reads project-local `.env` files while walking up from the current folder.
- Use global `HEYGEN_API_KEY` only when no client is configured. For client work, do not rely on the global key.
- If authentication fails, ask the user to regenerate the key in HeyGen Settings > API and save it again.

Per-client encrypted keys are stored under:

```text
%USERPROFILE%\.heygen\clients\<client-slug>.key
```

Recommended client project files:

```text
client-project/
  .env
  heygen.client.json
```

`.env` may contain secrets and must not be committed:

```env
HEYGEN_CLIENT=farallon
HEYGEN_API_KEY=...
HEYGEN_AVATAR_ID=...
HEYGEN_VOICE_ID=...
HEYGEN_STYLE_ID=...
```

For client work, `HEYGEN_CLIENT` must match the `-Client` value; otherwise the wrapper will ignore that `.env` API key to avoid charging the wrong account.

`heygen.client.json` contains non-secret defaults:

```json
{
  "client": "farallon",
  "avatar_id": "avatar_or_look_id",
  "voice_id": "voice_id_if_default_exists",
  "style_id": "",
  "notes": "Default presenter clone for Farallon."
}
```

## Wrapper

Use the PowerShell wrapper:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" <command> -Client "<client>"
```

Useful commands:

```powershell
# Account, wallet, and billing details
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" client-show -Client "farallon"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" me -Client "farallon"

# Price first, before upload or generation
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" price-audio -Client "farallon" -FilePath "E:\path\voice.wav" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" price-text -Client "farallon" -Text "Script to speak" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" price-duration -Client "farallon" -ExpectedSeconds 30 -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" price-translation -Client "farallon" -ExpectedSeconds 20 -OutputLanguage "Spanish (Spain)" -TranslationMode speed

# List discovery resources
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" styles-list -Client "farallon"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatars-list -Client "farallon" -Ownership private -Limit 20
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" voices-list -Client "farallon" -VoiceType private -Limit 20

# Plan and create a new look for an existing avatar
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-look-plan -Client "farallon" -Name "Farallon - Kitchen Tour Look" -AvatarId "<base-look-id>" -Prompt "Same person, elegant blazer, luxury kitchen background, warm natural light" -ReferenceImagePath "E:\path\kitchen-reference.jpg"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-look-create -Client "farallon" -Name "Farallon - Kitchen Tour Look" -AvatarId "<base-look-id>" -Prompt "Same person, elegant blazer, luxury kitchen background, warm natural light" -ReferenceImagePath "E:\path\kitchen-reference.jpg" -ConfirmSpend
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-look-get -Client "farallon" -AvatarId "<new-look-id>"

# Audio-based avatar video after confirmation
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-audio-create -Client "farallon" -FilePath "E:\path\voice.wav" -AvatarId "<avatar-id-or-clone-id>" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p -Title "Title" -Wait -OutputPath "E:\path\video.mp4"

# Text/script-based avatar video after confirmation
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-text-create -Client "farallon" -Text "Script to speak" -AvatarId "<avatar-id-or-clone-id>" -VoiceId "<voice-id>" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p -Title "Title" -Wait -OutputPath "E:\path\video.mp4"

# Precise avatar/image video create using raw v3 body JSON
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-create -BodyJson '{"type":"avatar","avatar_id":"<avatar-id>","script":"Hello world","voice_id":"<voice-id>"}' -Wait

# Poll, list, and download
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-get -VideoId "<video-id>"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-list -Limit 10
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-download -VideoId "<video-id>"
```

## Video Translation Workflow

Use this when the user wants an existing video dubbed into another language with cloned voice and lip-sync.

1. Confirm the client and source video.
2. Run `video-translation-languages` and use HeyGen's exact target-language name.
   Use the same exact-name rule for `InputLanguage`; pass `Spanish`, not `es`.
3. Determine the source duration or the selected `StartTime`/`EndTime` segment duration.
4. Run `price-translation` with the duration, target languages, and `speed` or `precision` mode.
5. Run `video-translation-plan` to preview the exact v3 request and obtain an idempotency key.
6. Present the cost and configuration, then wait for explicit approval.
7. Only after approval, run `video-translation-create` with the same `-IdempotencyKey` and `-ConfirmSpend`.
8. Use `-Wait` for a one-off job. Use `-OutputPath` for one target language or `-OutputDirectory` for a batch.
9. Poll later with `video-translation-get`, list jobs with `video-translation-list`, or retrieve outputs with `video-translation-download`.

```powershell
# Read-only discovery and quote
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-translation-languages -Client "farallon"
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" price-translation -Client "farallon" -ExpectedSeconds 20 -OutputLanguage "Spanish (Spain)" -TranslationMode speed

# Non-spending plan
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-translation-plan -Client "farallon" -VideoUrl "https://example.com/source.mp4" -OutputLanguage "Spanish (Spain)" -TranslationMode speed -ExpectedSeconds 20

# Billable request only after explicit approval
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" video-translation-create -Client "farallon" -VideoUrl "https://example.com/source.mp4" -OutputLanguage "Spanish (Spain)" -TranslationMode speed -ExpectedSeconds 20 -IdempotencyKey "<key-from-plan>" -ConfirmSpend -Wait -OutputPath "E:\path\translated.mp4"
```

## Workflow

1. Ask which client is generating.
2. Resolve the client with `client-show -Client <client>`.
3. Ask for the clone/avatar ID, or list avatars if the user does not remember.
4. Ask for voice ID only if needed and not saved for the client.
5. Ask whether the input is a voice note, final script/text, prompt-to-video, source video for translation, new avatar look, or raw API job.
6. Ask whether this is Avatar V, Avatar IV, Seedance/external b-roll, or a combined workflow. Do not assume.
7. Collect only the remaining configuration needed to quote: aspect ratio, resolution, duration or duration estimate, output path, and whether to download locally.
8. Run `me` if wallet balance is relevant or not already known.
9. Run the matching price command. For audio, use `price-audio` before uploading the audio. For text/script, use `price-text`; if it is a creative prompt rather than final script, ask for target duration or use `price-duration`. For translation, use `price-translation` once the source or selected-segment duration and target-language count are known.
10. Present the price quote and configuration in chat, then wait for the user's explicit confirmation.
11. After confirmation, run the creation command. Use `avatar-audio-create` for voice notes, `avatar-text-create` for scripts, `video-translation-create -ConfirmSpend` for source-video translation, and `avatar-look-create -ConfirmSpend` for new avatar looks. Use `video-agent-create` only after a target duration quote when HeyGen should script and compose the video.
12. Use `-Wait` for one-off jobs unless the user asks to run asynchronously.
13. For completed videos, report the `video_page_url`, local file path when downloaded, video ID, final duration, and actual wallet change when checked.

## Audio-Based Avatar Workflow

Use this when the user provides a voice note, WAV, MP3, or recorded audio and wants a clone/avatar to speak it. This path does not need text and should not ask for a script.

1. Inspect local audio duration. Prefer WAV because `price-audio` can read it directly.
2. Quote the cost before upload or generation.
3. Ask for explicit confirmation.
4. After confirmation, run `avatar-audio-create`. This uploads the audio as an asset, creates the video with `audio_asset_id`, waits when requested, and downloads when `-OutputPath` is provided.

For Avatar V 16:9 1080p:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" price-audio -Client "farallon" -FilePath "E:\path\voice.wav" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p
```

After confirmation:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-audio-create -Client "farallon" -FilePath "E:\path\voice.wav" -AvatarId "a22dfaa439f8482da84149e34ff64cf9" -Engine avatar_v -AspectRatio "16:9" -Resolution 1080p -Title "Title" -Wait -OutputPath "E:\path\output.mp4"
```

## Text-Based Avatar Workflow

Use this when the user provides final words for the avatar to speak.

1. Estimate spoken duration with `price-text`, or use `price-duration` when the user gives a target runtime.
2. Quote the cost and ask for confirmation.
3. After confirmation, run `avatar-text-create`.
4. If a specific voice is needed, pass `-VoiceId`; otherwise the avatar default voice may be used where supported.

For creative prompt-to-video requests where the script is not final, do not treat prompt length as duration. Ask for target duration first, then quote with `price-duration`.

## Avatar Look Creation Workflow

Use this when the user wants a new look, outfit, pose, background, or style for an existing avatar. HeyGen's v3 API creates looks with `POST /v3/avatars` and `type = "prompt"`. To keep identity consistent, pass the existing base look as `-AvatarId`; reference images can be added as local paths, HTTPS URLs, or existing asset IDs.

1. Confirm the client.
2. Identify the base look ID. If the user only has an avatar group ID, try `avatar-looks-list`; if HeyGen does not return looks, ask the user for the look ID from the dashboard before creating.
3. Ask for a concise name for the new look.
4. Ask for the look prompt: outfit, setting/background, pose, expression, lighting, and brand style.
5. Add up to 3 reference images using `-ReferenceImagePath`, `-ReferenceImageUrl`, or `-ReferenceImageAssetId`.
6. Run `avatar-look-plan` first. This does not upload images and does not create a look.
7. Present the exact plan and ask for explicit confirmation.
8. Only after confirmation, run `avatar-look-create` with `-ConfirmSpend`.
9. Report the returned `avatar_item.id` as the new look ID. Use `avatar-look-get` to check status and supported engines.

Example:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-look-plan -Client "laura-almeyda" -Name "Laura - Luxury Listing Look" -AvatarId "<base-look-id>" -Prompt "Same person, professional realtor, cream blazer, bright luxury kitchen background, warm natural light, trustworthy smile" -ReferenceImagePath "E:\SASA SOCIAL\Laura Almeyda\CONTENT\reference.jpg"
```

After the user confirms:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" avatar-look-create -Client "laura-almeyda" -Name "Laura - Luxury Listing Look" -AvatarId "<base-look-id>" -Prompt "Same person, professional realtor, cream blazer, bright luxury kitchen background, warm natural light, trustworthy smile" -ReferenceImagePath "E:\SASA SOCIAL\Laura Almeyda\CONTENT\reference.jpg" -ConfirmSpend
```

## Current API Notes

- v3 is HeyGen's active API platform.
- Avatar creation endpoint: `POST /v3/avatars`.
- New looks for an existing avatar use `type = "prompt"` plus a base `avatar_id`; optional `reference_images` can use URL or asset ID inputs.
- Video Agent endpoint: `POST /v3/video-agents`.
- Video status endpoint: `GET /v3/videos/{video_id}`.
- Asset upload endpoint: `POST /v3/assets`.
- Current user and wallet endpoint: `GET /v3/users/me`.
- Video translation endpoints: `GET/POST /v3/video-translations`, `GET /v3/video-translations/{video_translation_id}`, and `GET /v3/video-translations/languages`.
- The official HeyGen CLI is preferred if installed, but this plugin wrapper works directly on Windows without requiring WSL.
- This wrapper does not replace the official OAuth HeyGen plugin. OAuth can remain connected to SASA's main account; this plugin is the per-client Direct API path.


## Version 0.2.0 API routing

Read ../../UNIVERSAL.md and ../../contracts/ENDPOINTS.md before selecting a model. Use the universal runner for current model endpoints and inspect its contract command before assembling requests. Avatar 6 and Voice 1 controls and polling paths differ from older application APIs. Preserve the explicitly selected client throughout every request. Reuse a client already identified in this chat. Review current pricing before approving generation.
