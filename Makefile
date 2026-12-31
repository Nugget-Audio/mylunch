CROSS_COMPILE ?= arm-linux-gnueabihf-
CC            := $(CROSS_COMPILE)gcc
STRIP         := $(CROSS_COMPILE)strip

# Paths are overridable: make NUGGET_DIR=/path/to/nugget/main FFMPEG_DIR=/path/to/ffmpeg
NUGGET_DIR  ?= ../!nugget/main
INNILIB_DIR ?= $(NUGGET_DIR)/innilib
VIDEO_DIR   ?= $(NUGGET_DIR)/video
STAGE_DIR   ?= dist
FFMPEG_DIR  ?= third_party/ffmpeg_arm_static
VERSION     ?= $(shell git describe --tags --always --dirty 2>/dev/null || echo dev)
CFLAGS      := -O2 -Wall -Wextra -D_FILE_OFFSET_BITS=64 -D_TIME_BITS=64 -MMD -MP -DPEAR_VERSION=\"$(VERSION)\" -I$(INNILIB_DIR)/include -I$(VIDEO_DIR)/include -Ithird_party -I$(FFMPEG_DIR)/include
LDFLAGS     := $(INNILIB_DIR)/build/libinni.a $(INNILIB_DIR)/third_party/fdk-aac/lib/libfdk-aac.a $(FFMPEG_DIR)/lib/libavformat.a $(FFMPEG_DIR)/lib/libavcodec.a $(FFMPEG_DIR)/lib/libswresample.a $(FFMPEG_DIR)/lib/libavutil.a -lpthread -lm -ldl

TARGET    := build/mylunch
SRCS      := src/main.c src/ui_gfx.c src/ipod_db.c src/audio_player.c src/album_art.c src/photos.c src/video_player.c src/lyrics.c src/inni_theme.c
OBJS      := $(patsubst src/%.c,build/%.o,$(SRCS))

.PHONY: all clean stage

all: $(TARGET)

build:
	mkdir -p build

$(INNILIB_DIR)/build/libinni.a:
	$(MAKE) -C $(INNILIB_DIR) CROSS_COMPILE=$(CROSS_COMPILE)

build/%.o: src/%.c | build
	$(CC) $(CFLAGS) -c $< -o $@

$(TARGET): $(OBJS) $(INNILIB_DIR)/build/libinni.a Makefile
	$(CC) $(OBJS) -o $@ $(LDFLAGS)
	$(STRIP) --strip-unneeded $@

stage: $(TARGET)
	mkdir -p $(STAGE_DIR)/.mylunch/fonts
	mkdir -p $(STAGE_DIR)/.mylunch/icons
	rm -rf $(STAGE_DIR)/.mylunch/lib
	cp $(TARGET) $(STAGE_DIR)/.mylunch/mylunch
	cp assets/fonts/*.ttf $(STAGE_DIR)/.mylunch/fonts/
	cp assets/icons/*.svg $(STAGE_DIR)/.mylunch/icons/
	mkdir -p $(STAGE_DIR)/.mylunch/themes
	cp -r InnioasisTheme/* $(STAGE_DIR)/.mylunch/themes/
	cp assets/APP_MANIFEST.NUG $(STAGE_DIR)/.mylunch/APP_MANIFEST.NUG
	cp assets/APP_ICN.PNG $(STAGE_DIR)/.mylunch/APP_ICN.PNG

-include $(OBJS:.o=.d)

clean:
	rm -rf build
