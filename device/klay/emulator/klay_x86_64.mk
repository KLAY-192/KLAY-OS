# NOIR OS development product for the upstream AOSP x86_64 emulator.
# This is a reproducible platform target, not a physical-phone device tree.

$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_x86_64.mk)

PRODUCT_NAME := klay_x86_64
PRODUCT_DEVICE := generic_x86_64
PRODUCT_BRAND := NOIR
PRODUCT_MODEL := NOIR OS Emulator
PRODUCT_MANUFACTURER := NOIR
PRODUCT_CHARACTERISTICS := emulator

PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceProduct=klay_x86_64

# Native framework resources shipped inside the NOIR system image.
PRODUCT_PACKAGE_OVERLAYS += device/klay/emulator/overlay

# Branded boot animation generated during AOSP product integration.
PRODUCT_COPY_FILES += \
    device/klay/emulator/bootanimation/bootanimation.zip:system/media/bootanimation.zip

# Product identity exposed by the installed NOIR platform.
PRODUCT_SYSTEM_PROPERTIES += \
    ro.noir.os.name=NOIR_OS \
    ro.noir.os.version=0.1-dev \
    ro.noir.os.channel=development
