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
