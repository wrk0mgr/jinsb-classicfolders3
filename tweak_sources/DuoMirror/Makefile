# DuoMirror - the two-display iPhone for the left hand. Built for jinsb with tools/add_tweak.sh.
TARGET := iphone:clang:latest:15.0
ARCHS = arm64e
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = DuoMirror
DuoMirror_FILES = Tweak.x
DuoMirror_CFLAGS = -fobjc-arc
DuoMirror_FRAMEWORKS = UIKit

include $(THEOS_MAKE_PATH)/tweak.mk
