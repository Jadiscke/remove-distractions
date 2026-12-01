# Developer ID Application certificate

Paid Apple Developer **Account Holder** only. Needed to sign + notarize Mac app builds that embed the content-filter **system extension** for direct download (not Mac App Store). Cap: five Developer ID Application certs per team.

## Create (Apple Developer site)

1. Open [Certificates, Identifiers & Profiles](https://developer.apple.com/account/resources/certificates/list) → **Certificates** → **+**.
2. Under **Software**, choose **Developer ID Application** → Continue.
3. Create a CSR in **Keychain Access** → Certificate Assistant → **Request a Certificate From a Certificate Authority** (save to disk; leave email CA unchecked).
4. Upload the `.certSigningRequest` → Continue → **Download** the `.cer`.

Alternate: **Xcode → Settings → Accounts → [team] → Manage Certificates → + → Developer ID Application**.

## Install

1. Double-click the `.cer` (or import into **login** keychain). It should show under **My Certificates** with its private key.
2. Confirm the identity:

```bash
security find-identity -vp codesigning
# Expect: "Developer ID Application: Your Name (TEAMID)"
```

3. To share with another Mac: Account Holder exports the identity as `.p12` from Keychain Access (include private key), plus the `.cer` from the developer site; recipient double-clicks both. Protect the `.p12` password.

## Use for notarized Mac + system extension

1. Sign the host app **and** embedded `ContentFilter.systemextension` with that **Developer ID Application** identity (Hardened Runtime + timestamp). Prefer Release entitlements (`system-extension.install`, content-filter system-extension NE entitlement, App Group).
2. Archive/export → `xcrun notarytool submit … --wait` → `xcrun stapler staple` the `.app`.
3. Install under `/Applications`, run **Request system extension activation**, approve in **System Settings**, then **Configure NEFilterManager**.

Runtime/activation detail: [local-testing.md](local-testing.md). Official cert help: [Create Developer ID certificates](https://developer.apple.com/help/account/certificates/create-developer-id-certificates/).
