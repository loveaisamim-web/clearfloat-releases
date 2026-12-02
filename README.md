# clearfloat-releases — PUBLIC releases repo (APK + version.json ONLY)

This repo holds **no source code**. It holds only the built ClearFloat
APK (as a GitHub Release) and `version.json`, so the ClearFloat app on
the phone can check for updates and download them — with no login
and no token in the app.

- Source code (private): `loveaisamim-web/clearfloat` — never public.
- This repo (public): `loveaisamim-web/clearfloat-releases`
  - `version.json` — latest version, APK size, changelog.
  - Release `latest` — the newest `app-release.apk`, signed with the
    one fixed ClearFloat keystore, so Android accepts it as an update
    without uninstall.

## How an update gets here (automatic)

1. New code is pushed (Termux) to the PRIVATE `clearfloat` repo.
2. GitHub Actions there builds the signed release APK.
3. Actions publishes the APK to this repo's `latest` Release and
   updates `version.json` here with the real APK size.
4. The app on the phone opens, checks `version.json` here, and shows
   the animated update dialog (version, size, date, what's new).

## Install by hand

Download `app-release.apk` from **Releases → latest** (or `latest`
tag) and install it. First install: grant Overlay + Accessibility
inside the app, then test with Facebook Lite first.

## Do NOT put source code in this repo

If you ever see `.kt`, `.kts` or `AndroidManifest.xml` files here,
something went wrong — this repo must stay APK + version.json only.
