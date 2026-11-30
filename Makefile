# DataCivicLab — Partecipate Monitor
TOOLKIT = toolkit
PYTHON ?= python
PREFIX = partecipate-pubbliche

DATASETS := $(shell find datasets -name dataset.yml 2>/dev/null | sort)
COMPOSE := $(shell find compose -name dataset.yml 2>/dev/null | sort)

.PHONY: run check test compose registry registry-write dashboard clean help

run:
	@for f in $(DATASETS); do \
		echo "=== $$f ==="; \
		$(TOOLKIT) run --config "$$f" || exit 1; \
	done

check:
	@for f in $(DATASETS); do \
		$(TOOLKIT) run preflight --config "$$f" > /dev/null 2>&1 || exit 1; \
	done
	@echo "All configs valid"

# Mart-only compose: richiede i clean locali di mef_partecipazioni (`make run`).
compose:
	@for f in $(COMPOSE); do \
		echo "=== $$f ==="; \
		$(TOOLKIT) run mart -c "$(CURDIR)/$$f" -y 2026 || exit 1; \
	done

# Contratti dei mart: richiede out/data/mart (gira dopo `make run`, non in check).
test:
	$(PYTHON) -m pytest tests/ -q

registry:
	$(TOOLKIT) registry build --prefix $(PREFIX)

registry-write:
	$(TOOLKIT) registry build --prefix $(PREFIX) --write

dashboard:
	cd dashboard && streamlit run app.py

clean:
	rm -rf out/

help:
	@grep -E '^[a-zA-Z_-]+:' Makefile | sort
