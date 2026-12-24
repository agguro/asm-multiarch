ROOT := ../../..
PROGRAM := facrecursive
SHORT := facrec
PROFILE_ARGS := 12
INCLUDES := ../recursive.inc
include ../timed.mk
.PHONY: probe
probe: debug
	python3 probe.py build/debug/$(PROGRAM)/$(PROGRAM)
