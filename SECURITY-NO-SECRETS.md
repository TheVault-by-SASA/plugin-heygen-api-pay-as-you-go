# Security: No Secrets Included

This public lead magnet does not include API keys, `.env` files, encrypted key files, private client media, logs, cookies, browser profiles, or generated videos.

Users must bring their own HeyGen API key and save it locally after installation:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" save-key -Client "your-client" -Key "<your-heygen-api-key>"
```

Expected placeholders:

- `<your-heygen-api-key>`
- `<client>`
- `<avatar-id-or-clone-id>`
- `<voice-id>`
- `<group-id>`
- `<video-id>`

Do not commit:

- `.env` or `.env.*`
- `%USERPROFILE%\.heygen\clients\*.key`
- API request/response dumps with private URLs
- private audio/video/image files
- generated videos

If a secret is accidentally committed, immediately revoke the key in HeyGen, remove it from history, rotate any affected credentials, and rerun:

```powershell
powershell -ExecutionPolicy Bypass -File ".\scripts\check-no-secrets.ps1" -Path "."
```
