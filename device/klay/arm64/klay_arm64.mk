# NOIR OS generic ARM64 system-image foundation.
# This builds a GSI-style system image, not complete phone firmware.
# A target device must meet the GSI requirements and provide its own
# compatible boot, vendor, kernel, firmware, and partition configuration.

$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_arm64.mk)

# AOSP's aosp_arm64 product gates these release settings on TARGET_PRODUCT
# being exactly "aosp_arm64". KLAY uses its own product name, so apply the
# Android 15 GSI release policy explicitly.
MODULE_BUILD_FROM_SOURCE ?= true
$(call inherit-product, $(SRC_TARGET_DIR)/product/gsi_release.mk)

PRODUCT_NAME := klay_arm64
PRODUCT_DEVICE := generic_arm64
PRODUCT_BRAND := NOIR
PRODUCT_MODEL := NOIR OS ARM64 GSI
PRODUCT_MANUFACTURER := NOIR

# The first KLAY framework, SystemUI, Launcher3, and Settings overlays are
# shared with the existing x86_64 development product.
PRODUCT_PACKAGE_OVERLAYS += device/klay/emulator/overlay

PRODUCT_COPY_FILES += \
    device/klay/arm64/bootanimation/bootanimation.zip:system/media/bootanimation.zip

PRODUCT_SYSTEM_PROPERTIES += \
    ro.noir.os.name=NOIR_OS \
    ro.noir.os.version=0.1-dev \
    ro.noir.os.channel=development \
    ro.noir.os.target=arm64-gsi
