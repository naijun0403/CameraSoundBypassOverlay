# Legacy Android.mk for older build systems
# This file provides compatibility with make-based builds

LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)

LOCAL_MODULE := CameraSoundBypassOverlay
LOCAL_MODULE_CLASS := APPS
LOCAL_PRODUCT_MODULE := true
LOCAL_PRIVILEGED_MODULE := false
LOCAL_RESOURCE_DIR := $(LOCAL_PATH)/res
LOCAL_MANIFEST_FILE := AndroidManifest.xml
LOCAL_SDK_VERSION := current
LOCAL_MODULE_TAGS := optional
LOCAL_CERTIFICATE := platform

# Overlay configuration
LOCAL_AAPT_FLAGS := --auto-add-overlay
LOCAL_AAPT_FLAGS += --extra-packages android

include $(BUILD_PACKAGE)
