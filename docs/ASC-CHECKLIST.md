# App Store Connect checklist (Prism for iOS 1.0)

App id **6798391677**, bundle **org.skyphusion.prism**, SKU **skyphusion-prism-ios**,  
display name **Prism for iOS**, marketing version **1.0.0** (build 26).

Use `asc` for API work; dashboard only for agreement/tax that CLI cannot do.

Full 1.0 release notes: **`docs/RELEASE-1.0.md`**.

## Before first public submit (1.0)

| Item | Status / action |
| --- | --- |
| Bundle ID | `org.skyphusion.prism` (Team `858878N47M`) |
| App record | **Prism for iOS** (id 6798391677) |
| IAP consumables | `credit.{5,20,50}` READY_TO_SUBMIT; en-US loc + review screenshots COMPLETE |
| Privacy nutrition labels | Must match `App/PrivacyInfo.xcprivacy`; list in "App Store privacy labels" below. No tracking |
| Privacy policy URL | `https://skyphusion.org/privacy.html` |
| AGPL source / license | Settings → Legal; github.com/skyphusion-labs/prism-ios |
| Support URL | `https://skyphusion.org` only. Never status.skyphusion.org: removed from the estate 2026-09-25 and NXDOMAIN since (see `App/LegalLinks.swift`); a dead support URL is a review finding |
| Export compliance | HTTPS only |
| Content rights | DOES_NOT_USE_THIRD_PARTY_CONTENT |
| Screenshots | iPhone 6.7" + 6.5" -- `docs/ASC-SCREENSHOTS.md` |
| App icon | AppIcon asset catalog |
| Age rating | AI content generation questionnaire |
| Plane | **0.4.36+** for Production JWS redeem |
| Paid Apps Agreement | Business section: agreement + bank + tax |

## Privacy / Info.plist (in repo)

- `NSPhotoLibraryUsageDescription` -- reference images for i2i / i2v  
- `NSPhotoLibraryAddUsageDescription` -- save generated images  
- `NSMicrophoneUsageDescription` -- STT recording  
- `NSCameraUsageDescription` -- vision / i2v stills  
- `NSFaceIDUsageDescription` -- optional biometric app lock  
- `CFBundleDisplayName` / `CFBundleName` -- **Prism for iOS**

## App Store privacy labels (must match `App/PrivacyInfo.xcprivacy`)

Set these in App Store Connect (owner step). Each is linked to the user, not used for tracking, purpose App Functionality.

| Label | Manifest type | What the app sends |
| --- | --- | --- |
| Identifiers, Device ID | `DeviceID` | Per-device client key and device name at enrollment |
| Identifiers, User ID | `UserID` | Playground username at sign-up and login |
| Purchases, Purchase History | `PurchaseHistory` | StoreKit signed transaction at credit redeem |
| User Content, Other User Content | `OtherUserContent` | Chat text and generation prompts |
| User Content, Photos or Videos | `PhotosorVideos` | Chat image attachments; i2i and i2v reference images |
| User Content, Audio Data | `AudioData` | Recorded or live audio sent for speech-to-text |

Limits: Xcode does not check these at build. Only an App Store Connect upload does. Audio retention is read from `prism-control-plane` `docs/CONTRACT.md` (uploaded media, 30 days); that text does not name speech-to-text input, so audio is declared on the safe side. The widget manifest declares no collected data.

## Screenshots

Shot list: **`docs/ASC-SCREENSHOTS.md`**.  
IAP review image: **`docs/iap-review-screenshot.png`** (already uploaded to all three products).

## API keys (local only)

```bash
asc auth status
asc apps list
export ASC_APP_ID=6798391677
asc iap list --app "$ASC_APP_ID"
```

## Product gates (pre-public)

| Gate | Check |
| --- | --- |
| Plane redeem | 0.4.36+ Production JWS; sandbox TestFlight buy → balance |
| Local StoreKit | Configuration.storekit → Top up → Xcode env redeem |
| TestFlight smoke | `docs/TESTFLIGHT.md` on device 1.0.0 |
| Privacy labels | Same six types as the manifest; no tracking |
| Review notes | Operator enrollment; control plane never stores chat |

## Pre-submit ASC pass (1.0.0)

1. `asc apps list` / app 6798391677 name **Prism for iOS**  
2. IAP three packs: localizations + screenshots COMPLETE  
3. Screenshots (iPhone 6.7" + 6.5") per `ASC-SCREENSHOTS.md`  
4. Privacy policy + support URLs live  
5. Age rating questionnaire  
6. Export compliance: HTTPS only  
7. Privacy nutrition labels  
8. **Review notes:**

```
Prism for iOS is a metered multimodal AI client. Enrollment uses a single-use
operator token (or recovery pcp_ key) stored in Keychain. Optional Face ID lock
gates the UI after background. Control plane never stores chat text.

IAP: consumable credit packs (5 / 20 / 50 USD) redeem via POST /v1/store/redeem
(StoreKit 2 signed transaction). Demo: enroll, Settings → Top up (sandbox),
chat once, More → Usage. Contact: conrad@skyphusion.org
```

9. Build **1.0.0 (26)** uploaded TestFlight; internal install once  
10. Attach IAPs to version 1.0.0 submission  

## Related

- `docs/RELEASE-1.0.md` -- release matrix  
- `docs/TESTFLIGHT.md` -- device smoke  
- `docs/apple-cli.md` -- identifiers  
- plane CONTRACT -- store redeem  
