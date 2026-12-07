# microG integration: GmsCore, Companion/Phonesky, GsfProxy + permission
# allowlists. Inherit this from your device.mk (or common device makefile):
#
#     $(call inherit-product, vendor/microG/common.mk)
#
# Requires a ROM with microG signature-spoofing support (crDroid/Lineage-based
# trees have it: the framework fakes the Google signature for com.google.android.gms
# and com.android.vending). Stock AOSP without that patch will not spoof.

PRODUCT_SOONG_NAMESPACES += \
    vendor/microG

PRODUCT_PACKAGES += \
    GmsCore \
    Phonesky \
    GsfProxy

# App stores: Aurora Store and F-Droid. Both are regular apps that install via
# the PackageInstaller session API.
PRODUCT_PACKAGES += \
    AuroraStore \
    FDroid

# Permissions helper (packages/apps/microg-permissions-helper, platform-signed
# headless app): applies the defaults the default-permissions XML below cannot
# express - AppOps modes (install-unknown for the stores, overlay for GmsCore)
# and approved "open by default" web domains. Config lives in the app's
# assets/config.json.
PRODUCT_PACKAGES += \
    microg-permissions-helper

# Android Auto (wired projection). Companion to the microG stack: needs the
# signature spoofing above plus MANAGE_USB allowlisted (see Android.bp).
# Runtime perms auto-granted via default-permissions-android-auto.xml.
PRODUCT_PACKAGES += \
    AndroidAuto

# Google TTS engine: Android Auto's onboarding needs one and Lineage ships
# none. Regular app; runtime perms auto-granted via
# default-permissions-google-tts.xml.
PRODUCT_PACKAGES += \
    GoogleTTS

# Static framework RRO: makes Android Auto the default holder of the
# SYSTEM_AUTOMOTIVE_PROJECTION role (static + systemOnly role; the holder is
# what grants REQUEST_COMPANION_PROFILE_AUTOMOTIVE_PROJECTION). Lives here
# instead of a device tree so any device inheriting common.mk gets it.
PRODUCT_PACKAGES += \
    MicroGFrameworkOverlay

# privapp-permissions: signature|privileged perms for the privileged microG apps
# and Android Auto (boot fails on user builds without this). default-permissions:
# auto-grant the runtime perms so the user skips the in-app permission wizard.
PRODUCT_COPY_FILES += \
    vendor/microG/permissions/privapp-permissions-microg.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-microg.xml \
    vendor/microG/permissions/privapp-permissions-microg-helper.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-microg-helper.xml \
    vendor/microG/permissions/default-permissions-microg.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/default-permissions/default-permissions-microg.xml \
    vendor/microG/permissions/privapp-permissions-android-auto.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-android-auto.xml \
    vendor/microG/permissions/default-permissions-android-auto.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/default-permissions/default-permissions-android-auto.xml \
    vendor/microG/permissions/default-permissions-google-tts.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/default-permissions/default-permissions-google-tts.xml

# sysconfig: exempt microG, Aurora, F-Droid and Android Auto from Doze / battery
# optimization (allow-in-power-save, shown as "Unrestricted" in Settings).
PRODUCT_COPY_FILES += \
    vendor/microG/sysconfig/microg.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/microg.xml \
    vendor/microG/sysconfig/aurora-store.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/aurora-store.xml \
    vendor/microG/sysconfig/fdroid.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/fdroid.xml \
    vendor/microG/sysconfig/android-auto.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/sysconfig/android-auto.xml

# GmsCore JNI libraries.
#
# GmsCore.apk sets android:extractNativeLibs="true", so the platform expects its
# native libs unpacked into the app's nativeLibraryDir
# (/product/priv-app/GmsCore/lib/arm64). But the APK is imported with
# preprocessed:true (required - it is presigned v2/v3, and letting Soong
# zipalign/repack it would invalidate that signature), and Soong does not extract
# JNI libs from a preprocessed prebuilt. The result is an empty lib dir: any app
# that dlopen()s a GmsCore-provided library fails with UnsatisfiedLinkError. The
# most visible casualty is Google Maps, which loads Cronet from Play Services
# (libcronet.*.so lives in GmsCore, not in Maps) and crashes instantly on launch.
#
# Ship the libs pre-extracted into the lib dir so nativeLibraryDir is populated.
# Wildcard-copied so a microG bump only needs the .so files refreshed (see
# update.sh), not this list. arm64 only - the device is arm64-v8a.
PRODUCT_COPY_FILES += $(foreach lib,\
    $(wildcard vendor/microG/proprietary/product/priv-app/GmsCore/lib/arm64/*.so),\
    $(lib):$(TARGET_COPY_OUT_PRODUCT)/priv-app/GmsCore/lib/arm64/$(notdir $(lib)))

# Android Auto / Google TTS split APKs: installed beside their bases by the
# Android.mk prebuilt modules (PRODUCT_COPY_FILES rejects .apk destinations,
# and the splits must keep their Google signature); the package scanner parses
# each app directory as a single cluster package, so the splits have to sit in
# the same directory as the base. Bump = replace the base + the splits
# together.
PRODUCT_PACKAGES += \
    AndroidAutoSplitConfigArm64V8a \
    AndroidAutoSplitConfigPt \
    AndroidAutoSplitConfigXxhdpi \
    GoogleTTSSplitConfigPt \
    GoogleTTSSplitConfigXxhdpi

# Google TTS native libs: the base sets extractNativeLibs=true, so the platform
# expects them unpacked into nativeLibraryDir (GmsCore pattern; the arm64 split
# is not shipped -- these files replace it). Wildcard-copied so a bump only
# needs the .so files refreshed. arm64 only - the device is arm64-v8a.
PRODUCT_COPY_FILES += $(foreach lib,\
    $(wildcard vendor/microG/proprietary/product/app/GoogleTTS/lib/arm64/*.so),\
    $(lib):$(TARGET_COPY_OUT_PRODUCT)/app/GoogleTTS/lib/arm64/$(notdir $(lib)))
