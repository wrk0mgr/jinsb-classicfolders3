# Dock5 - five icons in the floating dock of the two-display iPhone. Built for jinsb with tools/add_tweak.sh.
TARGET := iphone:clang:latest:15.0
ARCHS = arm64e
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = Dock5
Dock5_FILES = Tweak.xm
Dock5_CFLAGS = -fobjc-arc
Dock5_FRAMEWORKS = UIKit

include $(THEOS_MAKE_PATH)/tweak.mk
