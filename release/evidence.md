# Comet Pivot Release Evidence

Run timestamp: 2026-06-15 18:46 EDT
Automation job: `20260615-1836-comet-pivot.md`
Job source: auto-ideated

## Repositories

- iOS: `https://github.com/abelduarte/comet-pivot-ios`
- iOS commit: `5407000ae69602e9f3823acef5127787982e1fab`
- API: `https://github.com/abelduarte/comet-pivot-api`
- API commit: `3140f8b748d555080820a3ff522f41a9e8d144eb`
- API deploy workflow: `https://github.com/abelduarte/comet-pivot-api/actions/runs/27581262775`

## API

- Public base URL: `https://abel-duarte.com/api/comet-pivot`
- Health: `{"ok":true,"service":"comet-pivot-api"}`
- Fresh anonymous player: `{"playerId":"fresh-final-check","entries":[],"playerBest":null}`
- VPS path: `/opt/comet-pivot-api`
- Caddy route: `handle_path /api/comet-pivot*`
- Container port binding: `127.0.0.1:42381:8080`
- API tests: `npm test`, 3 passed

## iOS Verification

- Bundle ID: `com.abelduarte.cometpivot`
- Version/build: `1.0 (2)`
- SpriteKit static audit: 0 findings
- Simulator tests: `xcodebuild ... test`, exit 0
- XcodeBuildMCP launch: succeeded on iPhone 17 Pro simulator
- Screenshot: `/var/folders/wb/fpnp1n3d1759xm59536k6p8r0000gn/T/screenshot_optimized_3595312b-b1f3-49bb-8d50-46bf5056f39c.jpg`
- App icon inspected: `AppIcon-1024.png`, 1024 x 1024
- App icon SHA-256: `316a7483fbe9ac6ede02a10196357bc7b94fba40baff555dfc2226223c025086`

## IPA

- Install page: `https://abel-duarte.com/ipas/comet-pivot/`
- Direct IPA: `https://abel-duarte.com/ipas/comet-pivot/CometPivot.ipa`
- Manifest: `https://abel-duarte.com/ipas/comet-pivot/manifest.plist`
- Manifest bundle-version: `2`
- IPA SHA-256: `e930b06e943aed4029dcf2d686e80593c5466b26584c7f98bbe364dfd529b921`
- Manifest SHA-256: `9e5ccf7c34450354d06ce31371898f6765564d8151c7bfe90eed2c0287a9520f`
- Signing: Apple Development
- Profile expiry: 2026-08-29

## App Store Connect

- Read-only lookup: `/v1/apps?filter[bundleId]=com.abelduarte.cometpivot&limit=1`
- Result: no app record found
- Local lookup output: `tmp/appstore-connect/comet-pivot-app-lookup.json`
- Rerun lookup output: `tmp/appstore-connect/comet-pivot-app-lookup-rerun.json`, count 0
- Status: blocked before mutations or review submission
- Required next action: create the app record in App Store Connect for `com.abelduarte.cometpivot`, then provide the exact approved target/payload for any metadata mutation or review submission.
