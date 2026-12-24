ROOT := ../../..
PROGRAM := fibiterative
SHORT := fibonacci
include ../timed.mk

.PHONY: borrow
borrow: debug
	python3 borrow.py build/debug/$(PROGRAM)/$(PROGRAM)
