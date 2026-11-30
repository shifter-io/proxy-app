# Bunny release uploads through Gate

Use the Shifter Bunny Gate API for Windows and Linux uploads. The Storage
password and Bunny account key remain on the gateway. Do not retrieve those
credentials or use browser uploads when this API is available.

## Operator setup

- The gateway address, storage zone and upload token are recorded privately by
  the release operator, never in this repository.
- Client: `~/.local/bin/shifter-bunny`.
- Private config: `~/.config/shifter-release/bunny-gate.json` (mode 0600, holds
  the scoped token; never print or commit it).
- The token is restricted to the operator workstation's public IPv4 address. An
  ISP/VPN address change requires updating that token's allowlist.
- Access: GET/PUT under `apps/windows/` and `apps/linux/`, maximum 2 GiB per file.
  macOS, `desktop/`, other storage zones, listing, deletion and CDN administration
  are denied.

The client uses Python 3's standard library and streams data without creating
temporary package copies. It sends a SHA-256 header on upload and then
re-downloads the object through Gate to compare checksum and length.

## Upload a release

Use the actual version and build number. Preserve original `.nupkg` names.
Examples for a future release (substitute real local files and version):

```sh
~/.local/bin/shifter-bunny put /path/Shifter-Setup-win-x64.exe apps/windows/x64/1.0.2-4/shifter.exe
~/.local/bin/shifter-bunny put /path/Shifter.ProxyApp-1.0.2-stable-full.nupkg apps/windows/x64/1.0.2-4/Shifter.ProxyApp-1.0.2-stable-full.nupkg
~/.local/bin/shifter-bunny put /path/build-receipt.json apps/windows/x64/1.0.2-4/build-receipt.json

~/.local/bin/shifter-bunny put /path/shifter.AppImage apps/linux/x64/1.0.2-4/shifter.AppImage
~/.local/bin/shifter-bunny put /path/Shifter.ProxyApp-1.0.2-stable-full.nupkg apps/linux/x64/1.0.2-4/Shifter.ProxyApp-1.0.2-stable-full.nupkg
~/.local/bin/shifter-bunny put /path/build-receipt.json apps/linux/x64/1.0.2-4/build-receipt.json
```

`verify` in place of `put` compares an existing Storage object without writing.
An uncertain upload is not retried automatically. Check with `verify` before
retrying. Do not replace immutable published version objects with different bytes.

Uploads do not advance public download redirects or publish signed update feeds.
Uploading a new root-level file alone does not change those redirects. Verify
public CDN bytes independently, then use the separately authorized CDN
administration/signing workflow to promote a release. Do not manually alter a
signed `stable.json`, and do not modify the macOS release files or rules.

## Credential maintenance

Use the Bunny Gate CLI over verified SSH to inspect or update the exact token,
preserving its hash and unrelated grants. Follow the gateway's deployment
runbook for access. Never overwrite the complete policy file or broaden the
allowlist to all IPs to work around a changed workstation address.
