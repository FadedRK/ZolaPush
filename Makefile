THEOS ?= /root/theos
TOOLCHAIN := $(THEOS)/toolchain/linux/iphone/bin
CLANG ?= $(TOOLCHAIN)/clang
STRIP ?= $(TOOLCHAIN)/strip
LDID ?= $(TOOLCHAIN)/ldid
OTOOL ?= $(TOOLCHAIN)/otool
INSTALL_NAME_TOOL ?= $(TOOLCHAIN)/install_name_tool
SDK ?= $(THEOS)/sdks/iPhoneOS17.0.sdk

VERSION ?= 1.0.0
TARGET_TRIPLE := arm64-apple-ios15.0
BUILD_DIR := build
RELEASE_DIR := $(BUILD_DIR)/release
OUTPUT := $(BUILD_DIR)/ZolaPush.dylib

SRCS_OBJC := src/ZolaPush.m
SRCS_C := src/fishhook.c

COMMON_FLAGS := -target $(TARGET_TRIPLE) -isysroot $(SDK) -Oz -fvisibility=hidden -ffunction-sections -fdata-sections -Wall -Wextra -Wno-unused-parameter -Isrc
OBJC_FLAGS := $(COMMON_FLAGS) -fobjc-arc
C_FLAGS := $(COMMON_FLAGS)
LDFLAGS := $(TARGET_TRIPLE)
LINK_FLAGS := -target $(TARGET_TRIPLE) -isysroot $(SDK) -dynamiclib -install_name @rpath/ZolaPush.dylib \
              -framework Foundation -framework Security \
              -Wl,-dead_strip -Wl,-dead_strip_dylibs

.PHONY: all release clean verify

all: $(OUTPUT)

$(BUILD_DIR):
	@mkdir -p $(BUILD_DIR)

$(RELEASE_DIR):
	@mkdir -p $(RELEASE_DIR)

$(BUILD_DIR)/ZolaPush.o: $(SRCS_OBJC) | $(BUILD_DIR)
	$(CLANG) $(OBJC_FLAGS) -c $< -o $@

$(BUILD_DIR)/fishhook.o: $(SRCS_C) | $(BUILD_DIR)
	$(CLANG) $(C_FLAGS) -c $< -o $@

$(OUTPUT): $(BUILD_DIR)/ZolaPush.o $(BUILD_DIR)/fishhook.o
	$(CLANG) $(LINK_FLAGS) $^ -o $@
	$(STRIP) -x $@
	$(LDID) -S $@

release: $(OUTPUT) | $(RELEASE_DIR)
	cp $(OUTPUT) $(RELEASE_DIR)/ZolaPushA.dylib
	$(INSTALL_NAME_TOOL) -id @rpath/ZolaPushA.dylib $(RELEASE_DIR)/ZolaPushA.dylib
	$(LDID) -S $(RELEASE_DIR)/ZolaPushA.dylib
	cp $(OUTPUT) $(RELEASE_DIR)/ZolaPushB.dylib
	$(INSTALL_NAME_TOOL) -id @rpath/ZolaPushB.dylib $(RELEASE_DIR)/ZolaPushB.dylib
	$(LDID) -S $(RELEASE_DIR)/ZolaPushB.dylib
	cd $(RELEASE_DIR) && rm -f ZolaPush_v$(VERSION).zip && zip -9 ZolaPush_v$(VERSION).zip ZolaPushA.dylib ZolaPushB.dylib

verify: $(OUTPUT)
	@ls -lh $(OUTPUT)
	@$(OTOOL) -L $(OUTPUT)

clean:
	rm -rf $(BUILD_DIR)
