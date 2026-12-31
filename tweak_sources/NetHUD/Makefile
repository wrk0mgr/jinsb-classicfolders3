# NetHUD - network speed next to the status column (iPhone Duo layout). Built for jinsb with tools/add_tweak.sh.
TARGET := iphone:clang:latest:15.0
ARCHS = arm64e
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = NetHUD
NetHUD_FILES = Tweak.x
NetHUD_CFLAGS = -fobjc-arc
NetHUD_FRAMEWORKS = UIKit

include $(THEOS_MAKE_PATH)/tweak.mk
