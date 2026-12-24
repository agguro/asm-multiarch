# SPDX-License-Identifier: Apache-2.0
SHELL := /bin/bash
.DEFAULT_GOAL := help

PROJECT ?=
IMAGE ?=
FORMAT ?= idx8
CROP ?= 1
ORIENTATION ?= landscape
ifeq ($(ORIENTATION),portrait)
MAX_WIDTH ?= 480
MAX_HEIGHT ?= 800
else
MAX_WIDTH ?= 800
MAX_HEIGHT ?= 480
endif
GIGA_LIBDIR ?= ../lib
PYTHON ?= python3

export PROJECT IMAGE FORMAT CROP ORIENTATION MAX_WIDTH MAX_HEIGHT GIGA_LIBDIR

.PHONY: create help setup test
create:
	"$(PYTHON)" scripts/generate-image-app.py --project "$$PROJECT" --image "$$IMAGE" \
	    --format "$$FORMAT" --crop "$$CROP" --orientation "$$ORIENTATION" --max-width "$$MAX_WIDTH" \
	    --max-height "$$MAX_HEIGHT" --libdir "$$GIGA_LIBDIR"

setup:
	sudo apt install -y python3-pil

test:
	"$(PYTHON)" scripts/test-generator.py

help:
	@printf '%s\n' \
	    'Generate a standalone Arduino GIGA M7 image application:' \
	    '  make create PROJECT=../examples/agguro IMAGE=/path/logo.png' \
	    '  FORMAT=idx8|rgb565  CROP=1|0  ORIENTATION=landscape|portrait' \
	    '  MAX_WIDTH and MAX_HEIGHT default to display dimensions' \
	    '  GIGA_LIBDIR=../lib  (relative to this generator)' \
	    '  make test          Test generation without ARM compiler or hardware' \
	    '  make setup         Install host image conversion dependency'
