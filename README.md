# NASVEN Jyotish — Offline Android App

Standalone repository for the **NASVEN Jyotish** offline Android app, extracted
from [`nasven-system`](https://github.com/NavaSanganakah-Multiventures/nasven-system).

A fully offline chart app for practising astrologers: clients, kundli (D1 /
Moon / D9), Vimshottari dasha, panchang, gochar, consultations, reminders and
local PDF reports. **No login, no server, no network permission** — the
astrologer's client data never leaves the phone.

| | |
|---|---|
| Package | `com.nasven.astrology.offline` |
| Version | `0.4.0+4` |
| Stack | Flutter 3.50.1 / Dart 3.5+, sqflite |
| Min Android | see `android/app/build.gradle.kts` |

## Build

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
flutter build appbundle --release
```

Release builds are produced by `.github/workflows/release-android.yml` on a tag
(`v*`) or manual dispatch, and published as a GitHub Release with AAB, APKs and
`SHA256SUMS.txt`.

### Release secrets

| Secret | Purpose |
|---|---|
| `KEYSTORE_BASE64` | `base64 -w0 nasven-jyotish-upload.jks` |
| `KEYSTORE_PASSWORD` | upload keystore password |
| `KEY_ALIAS` | key alias |
| `KEY_PASSWORD` | key password |
| `R2_*` (optional) | mirror the release files to Cloudflare R2 |

Without the keystore secrets the workflow still builds an unsigned bundle and
says so in the run summary.

## Docs

- `MODULE_GUIDE.md` — implemented features, file-by-file map and current gaps.
- `PLAN.md` — product scope and the original milestone plan.
- Backend sync contract (separate repo):
  `backend/docs/mobile-sync.md` — the app is offline-first; sync is optional
  and not enabled yet.
