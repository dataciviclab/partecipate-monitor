# DataCivicLab — Partecipate Monitor
TOOLKIT = toolkit
PYTHON ?= python
PREFIX = partecipate-pubbliche

# Selezione anni: vuoto = tutti gli anni configurati;
# "latest" = ultimo anno configurato per ogni dataset; oppure lista
# esplicita comma-separated (es. 2023,2022).
# In CI arriva dal reusable (input `years` -> DCL_PIPELINE_YEARS).
YEARS ?= $(DCL_PIPELINE_YEARS)
STEP ?= all

DATASETS := $(shell find datasets -name dataset.yml 2>/dev/null | sort)
COMPOSE  := $(shell find compose -name dataset.yml 2>/dev/null | sort)

DATASET_BATCH := .tmp/datasets.txt
COMPOSE_BATCH := .tmp/compose.txt
CHECK_BATCH := .tmp/check.txt
YEAR_FLAG = $(if $(strip $(YEARS)),--years "$(strip $(YEARS))",)

config_for = $(firstword $(wildcard datasets/$(1)/dataset.yml compose/$(1)/dataset.yml))

.PHONY: run run-all run-batch run-raw run-clean run-mart batch-all \
        run/% status/% check test compose registry registry-write dashboard \
        clean clean-runs help FORCE

$(DATASET_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(DATASETS) > $@

$(COMPOSE_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(COMPOSE) > $@

$(CHECK_BATCH): FORCE
	@mkdir -p .tmp
	@printf '%s\n' $(DATASETS) $(COMPOSE) > $@

run: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step all $(YEAR_FLAG)

run-all: run compose

run-batch:
	@if [ -s batch.txt ]; then \
		$(TOOLKIT) run --batch batch.txt --step $(STEP) $(YEAR_FLAG); \
	else \
		echo "Nessun dataset da processare"; \
	fi

batch-all:
	@printf '%s\n' $(DATASETS) > batch.txt
	@echo "📦 $$(grep -c . batch.txt) dataset in batch.txt"

# Fasi del batch: richiedono gli input del layer in locale
# (raw per clean, clean per mart).
run-raw: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step raw $(YEAR_FLAG)

run-clean: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step clean $(YEAR_FLAG)

run-mart: $(DATASET_BATCH)
	@$(TOOLKIT) run --batch $(DATASET_BATCH) --step mart $(YEAR_FLAG)

run/% run-%:
	@cfg="$(call config_for,$*)"; \
	test -n "$$cfg" || { echo "❌ Dataset '$*' non trovato"; exit 1; }; \
	$(TOOLKIT) run --config "$$cfg" $(YEAR_FLAG)

status/% status-%:
	@cfg="$(call config_for,$*)"; \
	test -n "$$cfg" || { echo "❌ Dataset '$*' non trovato"; exit 1; }; \
	$(TOOLKIT) inspect runs --config "$$cfg"

check: $(CHECK_BATCH)
	@$(TOOLKIT) run preflight --batch $(CHECK_BATCH)

# Mart-only compose: richiede i clean locali di mef_partecipazioni (`make run`).
# Anno di run del compose: 2026 (invariato).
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
	rm -rf out/ .tmp/ batch.txt

clean-runs:
	rm -rf out/data/_runs/

FORCE:

help:
	@echo "partecipate-monitor — Makefile (toolkit)"
	@echo ""
	@echo "  make check                       preflight aggregato (dataset + compose)"
	@echo "  make run-all                     batch dataset + compose (mart)"
	@echo "  make run                         batch dataset"
	@echo "  make compose                     compose mart-only (-y 2026)"
	@echo "  make run-raw|run-clean|run-mart  batch dataset su un solo layer"
	@echo "  make run/<slug>                  pipeline di un dataset (es. run/mef-partecipazioni)"
	@echo "  make status/<slug>               ultimo run e stato di un dataset"
	@echo "  make batch-all + run-batch       esecuzione selettiva da batch.txt"
	@echo "  make test                        contratti dei mart"
	@echo "  make registry | registry-write   catalogo artifact"
	@echo "  make dashboard                   dashboard Streamlit"
	@echo "  make clean | clean-runs          pulizia output / run record"
	@echo ""
	@echo "Variabili: YEARS=latest|2023,2022  STEP=all|raw|clean|mart (run-batch)"
