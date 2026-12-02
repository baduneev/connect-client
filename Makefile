SHELL := /bin/bash
FLUTTER ?= flutter
DART ?= dart
CLANG_FORMAT ?= clang-format

.PHONY: help build check format native-build native-test native-check native-format native-format-check mobile-run mobile-deps mobile-check mobile-apk

help:
	@echo 'Connect client: mobile-app/ (Flutter/Kotlin), native-engine/ (portable C++20).'
	@echo 'Commands: mobile-run, mobile-check, mobile-apk, native-check, build, check.'

build: native-build mobile-apk
check: native-check mobile-check
format: native-format
	$(MAKE) -C mobile-app format

mobile-run mobile-deps mobile-check mobile-apk:
	$(MAKE) -C mobile-app $(patsubst mobile-%,%,$@)

native-build native-test native-check native-format native-format-check:
	@formatter="$(CLANG_FORMAT)"; \
	if [[ "$$formatter" == */* && "$$formatter" != /* ]]; then formatter="$(CURDIR)/$$formatter"; fi; \
	$(MAKE) -C native-engine $(patsubst native-%,%,$@) CLANG_FORMAT="$$formatter"
