## vendor_microG

Prebuilt [microG](https://microg.org) integration for LineageOS-style device
trees: GmsCore, the Companion / Play Store proxy (Phonesky) and GsfProxy, plus
Aurora Store, F-Droid and Android Auto, wired as system apps with the permission
allowlists they need.

### Use

In your `device.mk` (or a common device makefile):

    $(call inherit-product, vendor/microG/common.mk)

Rebuild. After first boot, open **microG Settings → Self-Check** — on a ROM
with signature spoofing everything should be green.

### What ships

| Module | Package | Privileged | Upstream |
|---|---|---|---|
| GmsCore | `com.google.android.gms` | yes | [microg/GmsCore](https://github.com/microg/GmsCore/releases) |
| Phonesky (Companion) | `com.android.vending` | yes | same releases |
| GsfProxy | `com.google.android.gsf` | no | [SaeedDev94/GsfProxy](https://github.com/SaeedDev94/GsfProxy/releases) (fork targeting SDK 36) |
| Aurora Store | `com.aurora.store` | no | [AuroraOSS/AuroraStore](https://gitlab.com/AuroraOSS/AuroraStore/-/releases) |
| F-Droid | `org.fdroid.fdroid` | no | [f-droid.org](https://f-droid.org/F-Droid.apk) |
| Android Auto | `com.google.android.projection.gearhead` | yes | Google Play (APK pulled via Aurora; `update.sh` does not track it) |
| Google TTS | `com.google.android.tts` | no | Google Play (APK pulled from a device; `update.sh` does not track it) |

APKs are **presigned — do not resign them**: the microG signing key is what the
framework spoof matches. GmsCore's JNI libs are pre-extracted into
`proprietary/product/priv-app/GmsCore/lib/arm64/` (apps such as Google Maps
`dlopen()` `libcronet` from there); `update.sh` refreshes them.

Android Auto is bundled because wired projection only works on top of this
stack: the app checks `MANAGE_USB` (signature|privileged) at startup — without
the grant it shows "communication error 22" and refuses to project — and its
Google API calls ride the signature spoofing above. Its allowlist covers every
`signature|privileged` permission the APK requests (generated against
`frameworks/base` — a missing entry fails the boot on user builds), its runtime
perms are auto-granted via `default-permissions-android-auto.xml`, and the
projection role holder is set by `MicroGFrameworkOverlay` below. The base APK
ships with its **config splits** (`split_config.arm64_v8a/pt/xxhdpi.apk`,
installed beside it by the `Android.mk` split prebuilts): the native libs live
in the arm64 split (loaded straight from the APK) and the onboarding UI's
density resources live in the xxhdpi split — a base-only install crashes the
onboarding with `Resources$NotFoundException`. The USB accessory entry point
(`gmscorecompat.FirstActivityImpl`) ships disabled in the APK manifest; the app
re-enables it on `BOOT_COMPLETED` by itself. Bump manually via Aurora —
`update.sh` does not track this app; pull the same split set.

Google TTS is bundled because Android Auto's onboarding requires a TTS engine
and Lineage ships none — without it every user hits a wall at first run (and
may assume they need Google apps/Maps). Its dangerous perms are auto-granted
via `default-permissions-google-tts.xml`; its native libs are pre-extracted
into `proprietary/product/app/GoogleTTS/lib/arm64/` (the base sets
`extractNativeLibs=true`; the arm64 split itself is not shipped), and the
pt/xxhdpi resource splits ship beside the base. Bump manually.

### Signature-spoofing requirement

microG only works when the framework recognizes the microG signature as
Google's. crDroid ships that on every variant; LineageOS/AOSP gate it to
debuggable builds, so this repo carries
`patches/frameworks/base/0001-Allow-microG-signature-spoofing-on-user-builds.patch`
(drops the `isDebuggable()` gate) and `vendorsetup.sh` applies it automatically
when `build/envsetup.sh` is sourced — a no-op on userdebug/eng, skipped or
harmless on crDroid. `repo sync` discards it; re-source envsetup and check for
`FAILED to apply`.

### What the wiring provides

- `privapp-permissions-microg.xml` → `/product/etc/permissions/` — required on
  user builds for the signature|privileged perms GmsCore/Phonesky request.
- `default-permissions-microg.xml` → auto-grants microG's runtime permissions
  (Android Auto's and Google TTS's have their own `default-permissions-*.xml`).
- `sysconfig/*.xml` → exempts microG and the stores from battery optimization
  (`allow-in-power-save`, shown as "Unrestricted").
- [`microg-permissions-helper`](https://github.com/Myghi63/android_packages_apps_microg-permissions-helper)
  → platform-signed headless app for what XML cannot express: AppOps modes
  (install-unknown for the stores, overlay for GmsCore), "open by default"
  web-domain approvals and the Android Auto notification-listener pre-grant.
  Config and rules live in its README.
- `MicroGFrameworkOverlay` → static framework RRO that makes Android Auto the
  default holder of the `SYSTEM_AUTOMOTIVE_PROJECTION` role (without it the
  projection companion profile is never granted and the app crashes at
  startup). Device-independent by design: inheriting `common.mk` is enough.

### Updating the prebuilts

    ./update.sh                  # pinned tag (GMS_TAG at the top of the script)
    GMS_TAG=latest ./update.sh   # follow the newest stable microG release

Pulls fresh APKs into `proprietary/` and prints each package's signer and
requested permissions so the allowlists can be refreshed. Needs `curl`, `jq`
and `unzip` (optionally `aapt2` / `keytool`).

## License

Apache-2.0 (`LICENSE`) for the wiring here: makefiles, `Android.bp`, scripts,
permission/sysconfig XMLs and the frameworks patch (which derives from
Apache-2.0 AOSP/LineageOS code). The bundled APKs remain under their upstream
licenses: microG components (GmsCore, Phonesky, GsfProxy) Apache-2.0; Aurora
Store and F-Droid GPLv3.
