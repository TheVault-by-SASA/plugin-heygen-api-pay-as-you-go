# Install In Codex

Install this Codex plugin from GitHub and follow its README:
https://github.com/TheVault-by-SASA/plugin-heygen-api-pay-as-you-go

## 1. Clone

```powershell
cd $HOME\plugins
git clone https://github.com/TheVault-by-SASA/plugin-heygen-api-pay-as-you-go.git heygen-api-pay-as-you-go
```

If `$HOME\plugins` does not exist:

```powershell
New-Item -ItemType Directory -Force -Path "$HOME\plugins"
```

## 2. Add To Local Marketplace

Open or create:

```text
%USERPROFILE%\.agents\plugins\marketplace.json
```

Add this plugin entry inside `plugins`:

```json
{
  "name": "heygen-api-pay-as-you-go",
  "source": {
    "source": "local",
    "path": "./plugins/heygen-api-pay-as-you-go"
  },
  "policy": {
    "installation": "AVAILABLE",
    "authentication": "ON_INSTALL"
  },
  "category": "Developer Tools"
}
```

Restart Codex, then enable the plugin if it is not enabled already.

## 3. Save A Client API Key

Use a real HeyGen API key from the client's HeyGen account:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" save-key -Client "your-client" -Key "<your-heygen-api-key>"
```

The key is encrypted for your Windows user and saved outside the plugin folder.

## 4. Optional Project Defaults

Inside a client project folder, create `heygen.client.json` for non-secret defaults:

```json
{
  "client": "your-client",
  "avatar_id": "avatar_or_clone_id",
  "voice_id": "default_voice_id",
  "style_id": ""
}
```

Do not commit `.env` files. If you use one locally, include `HEYGEN_CLIENT` so the wrapper can verify it matches the selected client.

## 5. Verify

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\plugins\heygen-api-pay-as-you-go\scripts\heygen-api.ps1" client-show -Client "your-client"
```

No paid generation happens until the assistant quotes the cost and receives explicit confirmation.
