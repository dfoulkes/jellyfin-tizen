# Jellyfin for Tizen: build and install runbook

Rebuilds the Samsung (Tizen) Jellyfin app against a current jellyfin-web, so it sends the client
identity Jellyfin 12 requires (INC-189). The server's check stays as it is.

## Build

Actions → **Build Jellyfin.wgt** → Run workflow. `web_ref` defaults to `release-12.4.z`; keep it matching
the server version. The artifact `Jellyfin-<version>-wgt` holds `Jellyfin.wgt`, its sha256 and `BUILD-INFO.txt`
(jellyfin-web and jellyfin-tizen commits, which certificate signed it). The widget version is taken from
jellyfin-web, so it is never `0.1.0`.

### Signing

- No secrets set: CI generates a throwaway author certificate. This works only where the TV accepts a
  plain Tizen author certificate.
- Stored certificate: set repository secrets `TIZEN_AUTHOR_P12_B64` (base64 of the `.p12`) and
  `TIZEN_AUTHOR_P12_PASSWORD`. Never commit either.
- TV needs a Samsung distributor certificate: it needs the Samsung account and the TV's DUID, which CI
  does not do. Build the `.wgt` locally per the README instead.

### First run: things to confirm

`build/Containerfile` was written without access to download.tizen.org. Check on the first run that
`TIZEN_STUDIO_VERSION` (5.6) and `TIZEN_PACKAGES` (`TV-SAMSUNG-Extension`) resolve, and that
`tizen certificate` and `tizen security-profiles add` accept the flags in `build/make-profile.sh`.

## Install (manual, on a LAN machine with the Tizen CLI)

CI cannot reach the TV, so this stays a manual step.

1. On the TV: uninstall the old Jellyfin app; Apps, then `12345`, turn Developer mode on, enter this PC's IP; restart.
2. `sdb connect <TV_IP>` then `sdb devices` for the target name.
3. `tizen install -n Jellyfin.wgt -t <TARGET>` (Samsung certificate: `tizen install-permit -t <TARGET>` first).
4. Verify: sign in from the TV, then check Jellyfin's log in Loki for a successful
   `POST /Users/authenticatebyname` and no `request.App` error.

Rollback: uninstall the app on the TV. Nothing on the server changes.
