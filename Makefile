# Makefile for rendering GitHub-flavored Markdown files to HTML

SHELL := /usr/bin/env bash
.SHELLFLAGS := -o pipefail -ec
.DELETE_ON_ERROR:

SERIES_TITLE ?= Designing a Language for Formal Verification
ARTICLE_URL_PREFIX ?= /

# Directories
SERIES_DIR := series
ADJUNCTS_DIR := adjuncts
TMP_DIR ?= /tmp
DEST_DIR ?= $(TMP_DIR)/formal-verification-series
SERIES_DEST := $(DEST_DIR)/series
ADJUNCTS_DEST := $(DEST_DIR)/adjuncts

# Find all markdown files
SERIES_MD := $(wildcard $(SERIES_DIR)/*.md)
ADJUNCTS_MD := $(wildcard $(ADJUNCTS_DIR)/*.md)
ALL_MD := $(SERIES_MD) $(ADJUNCTS_MD)

# Convert paths to build HTML files
INDEX_HTML ?= $(DEST_DIR)/index.html
INDEX_YAML := $(TMP_DIR)/formal-verification-index.yaml
SERIES_HTML := $(patsubst $(SERIES_DIR)/%.md,$(SERIES_DEST)/%.html,$(SERIES_MD))
ADJUNCTS_HTML := $(patsubst $(ADJUNCTS_DIR)/%.md,$(ADJUNCTS_DEST)/%.html,$(ADJUNCTS_MD))
ALL_HTML := $(INDEX_HTML) $(SERIES_HTML) $(ADJUNCTS_HTML)
ifndef NO_GZIP
ALL_HTML_GZIP := $(addsuffix .gz,$(ALL_HTML))
endif

# Tools and options
PANDOC ?= pandoc
SED ?= sed
TR ?= tr

# pandoc build options
PANDOC_OPTS += --ascii -f gfm -t html
ifdef ARTICLE_TEMPLATE
ARTICLE_PANDOC_OPTS := --standalone --template $(ARTICLE_TEMPLATE) --toc --shift-heading-level-by=1 --section-div
endif

.PHONY: all
all: $(ALL_HTML) $(ALL_HTML_GZIP)

DEST_DIRS := $(SERIES_DEST) $(ADJUNCTS_DEST) $(DEST_DIR)
$(DEST_DIRS):
	mkdir -p $@

.PHONY: clean
clean:
	rm -f $(SERIES_DEST)/*.html
	rm -f $(ADJUNCTS_DEST)/*.html
	rm -f $(INDEX_HTML) $(INDEX_YAML)

# Index: generate YAML metadata from markdown sources
$(INDEX_YAML): $(SERIES_MD) $(ADJUNCTS_MD) | $(TMP_DIR)
	@echo 'Generating $@'
	@{ \
	echo '---'; \
	echo 'title: $(SERIES_TITLE)'; \
	echo 'intro_href: "$(ARTICLE_URL_PREFIX)series/00-introduction.html"'; \
	echo 'series:'; \
	for f in $(sort $(SERIES_MD)); do \
		name=$$(basename "$$f" .md); \
		title=$$(grep '^title:' "$$f") && [ $$(wc -l <<< "$$title") -eq 1 ] || { echo "Error: need exactly one title line in $$f" >&2; exit 1; }; \
		case "$$name" in \
			draft-*) status="draft" ;; \
			todo-*)  status="todo" ;; \
			*)       status="complete" ;; \
		esac; \
		echo "- $$title" | $(SED) 's/$(SERIES_TITLE): //'; \
		echo "  href: \"$(ARTICLE_URL_PREFIX)series/$$name.html\""; \
		echo "  status: \"$$status\""; \
	done; \
	echo 'adjuncts:'; \
	for f in $(sort $(ADJUNCTS_MD)); do \
		name=$$(basename "$$f" .md); \
		title=$$(grep '^title:' "$$f") && [ $$(wc -l <<< "$$title") -eq 1 ] || { echo "Error: need exactly one title line in $$f" >&2; exit 1; }; \
		echo "- $$title"; \
		echo "  href: \"$(ARTICLE_URL_PREFIX)adjuncts/$$name.html\""; \
	done; \
	echo '---'; \
	} > $@
 
# Index: render YAML through pandoc template
$(INDEX_HTML): $(INDEX_TEMPLATE) $(INDEX_YAML) $(SERIES_HTML) $(ADJUNCTS_HTML) | $(DEST_DIR)
	@echo "Generating $@"
	@$(PANDOC) --standalone --template $(INDEX_TEMPLATE) -f markdown -t html $(INDEX_YAML) > $@

# The markdown sources link to sibling articles with their GitHub URLs so the links work when the sources are viewed on GitHub. When building the site, those links are rewritten to the built HTML under ARTICLE_URL_PREFIX. Lines containing "Source on GitHub" keep their GitHub URL.
GITHUB_BLOB := https://github.com/BebeSparkelSparkel/designing-a-language-for-formal-verification/blob/master

# General rule for converting Markdown to HTML
$(DEST_DIR)/%.html: %.md $(ARTICLE_TEMPLATE) | $(DEST_DIRS)
	@echo "Converting $< to $@"
	@ cat $< | \
		$(SED) 's/\\\(\\[{}]\)/\1/g' | \
		$(SED) -E '/Source on GitHub/!s,$(GITHUB_BLOB)/(series|adjuncts)/([^) ]*)\.md,$(ARTICLE_URL_PREFIX)\1/\2.html,g' | \
		$(SED) -f mark-code-block-newlines.sed | \
		$(PANDOC) $(PANDOC_OPTS) $(ARTICLE_PANDOC_OPTS) | \
		$(SED) 's/A/908345a0978235/g' | \
		$(SED) 's/lf492317/A/g' | \
		$(TR) '\nA' ' \n' | \
		$(SED) 's/908345a0978235/A/g' > $@

# Generate a list of all available documents
.PHONY: list
list:
	@echo "Available Series Documents:"
	@for file in $(SERIES_MD); do echo "  $$file"; done
	@echo "Available Adjunct Documents:"
	@for file in $(ADJUNCTS_MD); do echo "  $$file"; done

ifndef NO_GZIP
%.gz: %
	@$(GZIP_CMD) $< > $@
endif

# Help target
.PHONY: help
help:
	@echo "Available targets:"
	@echo "  all            - Convert all markdown files to HTML in the build directory"
	@echo "  clean          - Remove build directory"
	@echo "  list           - List all available markdown files"
	@echo "  help           - Show this help message"
