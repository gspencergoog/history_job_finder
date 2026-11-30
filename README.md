# History Job Explorer

A local-first Flutter Web PWA helping History BA undergraduates explore concrete non-defense career tracks, react to real roles, decode hidden work preferences, and share snapshots without accounts or a backend server.

## Features

- Guided Tasting Deck and 8-Track Explorer: Browse 16 verified non-defense roles across 8 History BA tracks (maritime heritage, medical history and bioethics, public history and NPS, archives and digital humanities, historic preservation and CRM, documentary and publishing, progressive policy and legal research, and museum operations). Filter by `WWII / Medical / Maritime`, `Permanent Year-Round`, `No MA/MLIS Gate`, or `Unrated`, with clear `Permanent` vs. `Seasonal / Term` and `BA Growth` vs. `MA / MLIS Gate` badges, tri-state `+` / `-` statement chips, non-auto-advancing reaction buttons, and 9 History-specific dealbreaker tags.
- Five-Axis Preference Decoder and Writing-Sample Guide: Decodes reactions across Daily Medium, Public Interaction, Work Setting, Runway and Credential Gate, and Subject Focus vs. Pay Floor while routing non-axis dealbreakers to a dedicated Guardrails card. Includes 4 locally editable PII-free resume templates, 5 alumni informational chat prompts, and a 3-to-5-page writing-sample guide with a local 1,500-character preparation notepad.
- Search Companion: Add custom postings with History flags and validated URLs, launch 21 specialized job boards plus 5 pre-filled LinkedIn boolean queries, filter 10 progressive U.S. hubs by region, and track the four-wave December 2026 to June 2027 hiring calendar.
- Isolated Local Storage and Zero-Backend Sharing: Saves locally under origin-isolated `history_job_finder_v1_state` keys with corrupt-storage backup and write-lock protection. Shares read-only snapshots via compressed `#s=` and `#b=` URL hashes (tagged with `"dm": "history"` to block cross-app imports), clipboard JSON copy/paste, Markdown summaries, and `.json` file backups.

## Local Development

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

## Production Build and GitHub Pages Deployment

Build with the repository subpath base href:

```bash
flutter build web --release --base-href /history_job_finder/
```

Pushing to `main` triggers [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml), which runs `flutter analyze`, `flutter test`, and deploys `build/web` to GitHub Pages (`Settings -> Pages -> Source: GitHub Actions`).

## Optional Private PII Denylist

`test/pii_scrubbing_test.dart` scans tracked source, web, test, and manifest files with generic structural rules (email addresses, phone numbers, and non-allowlisted `.edu` domains) and verifies that `.pii-denylist.local` stays gitignored and untracked.

To add private personal or local employer terms during local checks without committing them, create a gitignored `.pii-denylist.local` file in the repository root with one term per line (lines starting with `#` are ignored). In GitHub Actions, set an optional repository secret named `PII_DENYLIST` (newline- or comma-separated terms), which the deploy workflow passes to `flutter test`.
