SUBDIRS := $(wildcard */)

all debug release:
	@for dir in $(SUBDIRS); \
	do \
		$(MAKE) -C $$dir $@ || exit $$?; \
		echo; \
	done

.PHONY: all debug release

.DEFAULT_GOAL := all
