# WebAuthn Windows Hello Timing Test

A tiny local WebAuthn test page for comparing how quickly Windows Hello appears when called outside a password manager or browser extension.

This is useful when troubleshooting delays in apps that call Windows Hello. The page is served from `localhost` and the launcher opens a temporary browser profile with extensions disabled, so password-manager extensions should not intercept the passkey flow.

## Requirements

- Windows 10/11 with Windows Hello configured
- Microsoft Edge or Google Chrome
- One of the following for the local server:
  - Python (`python` or `py`)
  - Node.js (`node`)
  - PowerShell 7+ (`pwsh`) as a fallback server

## Quick Start On Windows

Open PowerShell in this repo and run:

```powershell
.\Start-WebAuthnTest.ps1
```

The launcher will:

1. Start a localhost server on `http://localhost:8765`.
2. Open Edge or Chrome with extensions disabled and a temporary browser profile.
3. Load `index.html`.

Click `Register Windows Hello Credential`, then click `Authenticate`.

## What To Measure

Compare these two things:

- How long it takes from clicking `Register` or `Authenticate` until the Windows Hello prompt appears.
- The total elapsed time printed by the page after Windows Hello completes.

If this local test shows Windows Hello immediately, but another app has a delay before the Windows Hello prompt appears, the delay is likely before Windows receives the biometric request.

## Notes

- The credential is created only for this local test origin and its credential ID is stored in browser `localStorage`.
- The page does not send data anywhere. It runs locally from `localhost`.
- Use the `Clear Saved Credential` button if you want to register again.
- If you see `SecurityError: This is an invalid domain`, make sure the page URL starts with `http://localhost:` and not `http://127.0.0.1:`.

## Manual Run

If you prefer not to use the launcher, serve this directory yourself and open the page from `localhost`, for example:

```powershell
python -m http.server 8765 --bind localhost
```

Then open:

```text
http://localhost:8765/index.html
```

For best isolation, launch the browser with extensions disabled.
