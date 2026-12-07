# Split APK prebuilts for the bundled apps (Android Auto, Google TTS).
#
# The base APKs are imported by Android.bp (android_app_import), but both
# need their config splits installed BESIDE the base: the package scanner
# parses an app directory as a single cluster package (ParsingPackageUtils
# .parseClusterPackage), and a base-only install is broken (Android Auto
# onboarding crashes on resources that live in split_config.xxhdpi).
#
# Why Android.mk and not PRODUCT_COPY_FILES or more android_app_import
# modules: PRODUCT_COPY_FILES rejects .apk destinations (build/make/core
# "Prebuilt apk found in PRODUCT_COPY_FILES ... use BUILD_PREBUILT instead"),
# and an android_app_import module installs one APK under a directory named
# after the module. LOCAL_PACKAGE_SPLITS (the APPS-class split support) is
# not usable either: it re-signs the splits, which would break the Google
# signature the base is signed with. An APPS prebuilt with
# LOCAL_CERTIFICATE := PRESIGNED + LOCAL_SDK_VERSION current takes the
# check-only path (app_prebuilt_internal.mk: copy + JNI/dex compression and
# alignment checks, the APK is never re-zipped), installs to LOCAL_MODULE_PATH
# under its original name (LOCAL_INSTALLED_MODULE_STEM) and skips dexpreopt.
#
# LOCAL_NO_STANDARD_LIBRARIES suppresses the module-name subdirectory APPS
# modules normally get (base_rules.mk "Apk and its attachments reside in its
# own subdir") -- same escape framework-res.apk uses. It is required here:
# the splits must land IN the base's app directory (one directory per app is
# what the scanner clusters on); in their own subdirectory each split would
# be scanned as a package on its own and rejected. Inert for APPS prebuilts
# otherwise (only base_rules.mk reads it on this path; the java_common.mk
# conflict with LOCAL_SDK_VERSION does not apply -- java_common is not
# included for APPS).

LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_MODULE := AndroidAutoSplitConfigArm64V8a
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_SRC_FILES := proprietary/product/priv-app/AndroidAuto/split_config.arm64_v8a.apk
LOCAL_INSTALLED_MODULE_STEM := split_config.arm64_v8a.apk
LOCAL_MODULE_PATH := $(TARGET_OUT_PRODUCT)/priv-app/AndroidAuto
LOCAL_NO_STANDARD_LIBRARIES := true
LOCAL_CERTIFICATE := PRESIGNED
# current: v2+-signed prebuilt -> check-only install path, never re-zipped.
LOCAL_SDK_VERSION := current
LOCAL_DEX_PREOPT := false
include $(BUILD_PREBUILT)

include $(CLEAR_VARS)
LOCAL_MODULE := AndroidAutoSplitConfigPt
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_SRC_FILES := proprietary/product/priv-app/AndroidAuto/split_config.pt.apk
LOCAL_INSTALLED_MODULE_STEM := split_config.pt.apk
LOCAL_MODULE_PATH := $(TARGET_OUT_PRODUCT)/priv-app/AndroidAuto
LOCAL_NO_STANDARD_LIBRARIES := true
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_SDK_VERSION := current
LOCAL_DEX_PREOPT := false
include $(BUILD_PREBUILT)

include $(CLEAR_VARS)
LOCAL_MODULE := AndroidAutoSplitConfigXxhdpi
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_SRC_FILES := proprietary/product/priv-app/AndroidAuto/split_config.xxhdpi.apk
LOCAL_INSTALLED_MODULE_STEM := split_config.xxhdpi.apk
LOCAL_MODULE_PATH := $(TARGET_OUT_PRODUCT)/priv-app/AndroidAuto
LOCAL_NO_STANDARD_LIBRARIES := true
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_SDK_VERSION := current
LOCAL_DEX_PREOPT := false
include $(BUILD_PREBUILT)

include $(CLEAR_VARS)
LOCAL_MODULE := GoogleTTSSplitConfigPt
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_SRC_FILES := proprietary/product/app/GoogleTTS/split_config.pt.apk
LOCAL_INSTALLED_MODULE_STEM := split_config.pt.apk
LOCAL_MODULE_PATH := $(TARGET_OUT_PRODUCT)/app/GoogleTTS
LOCAL_NO_STANDARD_LIBRARIES := true
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_SDK_VERSION := current
LOCAL_DEX_PREOPT := false
include $(BUILD_PREBUILT)

include $(CLEAR_VARS)
LOCAL_MODULE := GoogleTTSSplitConfigXxhdpi
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_SUFFIX := $(COMMON_ANDROID_PACKAGE_SUFFIX)
LOCAL_SRC_FILES := proprietary/product/app/GoogleTTS/split_config.xxhdpi.apk
LOCAL_INSTALLED_MODULE_STEM := split_config.xxhdpi.apk
LOCAL_MODULE_PATH := $(TARGET_OUT_PRODUCT)/app/GoogleTTS
LOCAL_NO_STANDARD_LIBRARIES := true
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_SDK_VERSION := current
LOCAL_DEX_PREOPT := false
include $(BUILD_PREBUILT)