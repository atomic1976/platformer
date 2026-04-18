# GitHub Actions setup

This project includes two workflows:

- `.github/workflows/ios-ci.yml` builds the app on an iOS Simulator for push, PR, and manual dispatch.
- `.github/workflows/ios-release.yml` archives and exports a signed `.ipa` from a manual workflow dispatch.

## Required GitHub secrets for signed release

Set these repository secrets:

- `APPLE_TEAM_ID`
- `BUNDLE_IDENTIFIER`
- `BUILD_CERTIFICATE_BASE64`
- `BUILD_CERTIFICATE_PASSWORD`
- `BUILD_PROVISION_PROFILE_BASE64`
- `PROVISIONING_PROFILE_NAME`
- `KEYCHAIN_PASSWORD`

## Create the base64 secrets

Certificate:

```bash
base64 -i Certificates.p12 | pbcopy
```

Provisioning profile:

```bash
base64 -i profile.mobileprovision | pbcopy
```

## Notes

- The simulator workflow disables code signing.
- The release workflow patches the placeholder bundle ID and development team before archiving.
- `xcpretty` is used in the workflows; GitHub's macOS runners already include Ruby, but if your runner image changes you may need `gem install xcpretty` as an extra step.
