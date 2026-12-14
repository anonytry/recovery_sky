#
# Copyright (C) 2024-2026 The OrangeFox Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Hardware platform (SM4450 "parrot"). Needed before device.mk is evaluated.
PRODUCT_PLATFORM := parrot

# Inherit the official TWRP/OFOX vendor common config
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit from the sky device
$(call inherit-product, device/xiaomi/sky/device.mk)

PRODUCT_DEVICE := sky
PRODUCT_NAME := fox_sky
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := sky
PRODUCT_MANUFACTURER := xiaomi
PRODUCT_GMS_CLIENTID_BASE := android-xiaomi
