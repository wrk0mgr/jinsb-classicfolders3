# Cylinder - built for jinsb with tools/add_tweak.sh (the effect code is in jinsb/Cylinder).
TARGET := iphone:clang:latest:15.0
ARCHS = arm64e
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = Cylinder
Cylinder_FILES = Tweak.x
Cylinder_CFLAGS = -fobjc-arc
include $(THEOS_MAKE_PATH)/tweak.mk
