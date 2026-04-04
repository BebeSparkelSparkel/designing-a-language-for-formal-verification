# Makefile for rendering GitHub-flavored Markdown files to HTML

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
ARTICLE_PANDOC_OPTS := --standalone --template $(ARTICLE_TEMPLATE)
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
	@echo "Generating $@"
	@{ \
	echo '---'; \
	echo 'title: Designing a Language for Formal Verification'; \
	echo 'series:'; \
	for f in $(sort $(SERIES_MD)); do \
		name=$$(basename "$$f" .md); \
		title=$$(grep -m1 '^# ' "$$f" | $(SED) 's/^# //'); \
		[ -z "$$title" ] && title="$$name"; \
		case "$$name" in \
			draft-*) status="draft" ;; \
			todo-*)  status="todo" ;; \
			*)       status="complete" ;; \
		esac; \
		echo "- title: \"$$title\""; \
		echo "  href: \"series/$$name.html\""; \
		echo "  status: \"$$status\""; \
	done; \
	echo 'adjuncts:'; \
	for f in $(sort $(ADJUNCTS_MD)); do \
		name=$$(basename "$$f" .md); \
		title=$$(grep -m1 '^# ' "$$f" | $(SED) 's/^# //'); \
		[ -z "$$title" ] && title="$$name"; \
		echo "- title: \"$$title\""; \
		echo "  href: \"adjuncts/$$name.html\""; \
	done; \
	echo '---'; \
	} > $@
 
# Index: render YAML through pandoc template
$(INDEX_HTML): $(INDEX_TEMPLATE) $(INDEX_YAML) $(SERIES_HTML) $(ADJUNCTS_HTML) | $(DEST_DIR)
	@echo "Generating $@"
	@$(PANDOC) --standalone --template $(INDEX_TEMPLATE) -f markdown -t html $(INDEX_YAML) > $@

# General rule for converting Markdown to HTML
$(DEST_DIR)/%.html: %.md $(ARTICLE_TEMPLATE) | $(DEST_DIRS)
	@echo "Converting $< to $@"
	@ cat $< | \
		$(SED) 's/\\\(\\[{}]\)/\1/g' | \
		$(SED) -f mark-code-block-newlines.sed | \
		$(PANDOC) $(PANDOC_OPTS) $(ARTICLE_PANDOC_OPTS) | \
		$(SED) 's/A/908345a0978235/g' | \
		$(SED) 's/lf492317/A/g' | \
		$(TR) '\nA' ' \n' | \
		$(SED) 's/908345a0978235/A/g' > $@

# Rule to convert a single file to clipboard (for manual use)
.PHONY: to-clipboard
to-clipboard:
	@if [ -z "$(FILE)" ]; then \
		echo "Usage: make to-clipboard FILE=path/to/file.md"; \
	else \
		cat $(FILE) | \
			$(SED) 's/\\\(\\[{}]\)/\1/g' | \
			$(SED) -f mark-code-block-newlines.sed | \
			$(PANDOC) $(PANDOC_OPTS) | \
			$(SED) 's/A/908345a0978235/g' | \
			$(SED) 's/lf492317/A/g' | \
			$(TR) '\nA' ' \n' | \
			$(SED) 's/908345a0978235/A/g' | \
			xclip -selection clipboard && \
		echo "Content from $(FILE) has been copied to clipboard for X"; \
	fi

# Generate a list of all available documents
.PHONY: list
list:
	@echo "Available Series Documents:"
	@for file in $(SERIES_MD); do echo "  $$file"; done
	@echo "Available Adjunct Documents:"
	@for file in $(ADJUNCTS_MD); do echo "  $$file"; done

# Convert a specific series file
.PHONY: series
series:
	@if [ -z "$(NUM)" ]; then \
		echo "Usage: make series NUM=XX"; \
	else \
		FILE=$$(find $(SERIES_DIR) -name "$(NUM)*.md" | head -1); \
		if [ -z "$$FILE" ];
		then echo "No series file starting with $(NUM) found"; \
		else $(MAKE) to-clipboard FILE=$$FILE; \
		fi; \
	fi

# Convert a specific adjunct file by partial name
.PHONY: adjunct
adjunct:
	@if [ -z "$(NAME)" ]; then \
		echo "Usage: make adjunct NAME=partial-name"; \
	else \
		FILE=$$(find $(ADJUNCTS_DIR) -name "*$(NAME)*.md" | head -1); \
		if [ -z "$$FILE" ];
		then echo "No adjunct file containing '$(NAME)' found"; \
		else $(MAKE) to-clipboard FILE=$$FILE; \
		fi; \
	fi

ifndef NO_GZIP
%.gz: %
	$(GZIP_CMD) $< > $@
endif

# Help target
.PHONY: help
help:
	@echo "Available targets:"
	@echo "  all            - Convert all markdown files to HTML in the build directory"
	@echo "  clean          - Remove build directory"
	@echo "  list           - List all available markdown files"
	@echo "  to-clipboard   - Copy a specific file's HTML to clipboard (usage: make to-clipboard FILE=path/to/file.md)"
	@echo "  series         - Copy a specific series file to clipboard by number (usage: make series NUM=01)"
	@echo "  adjunct        - Copy a specific adjunct file to clipboard by partial name (usage: make adjunct NAME=modules)"
	@echo "  help           - Show this help message"
