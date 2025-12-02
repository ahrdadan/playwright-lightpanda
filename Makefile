PYTHON ?= python3
VENV_DIR := venv
BIN_DIR := $(VENV_DIR)/bin
PYTHON_BIN := $(BIN_DIR)/python
PIP := $(BIN_DIR)/pip

.PHONY: init install start run stop status clean

init:
	@test -d $(VENV_DIR) || ($(PYTHON) -m venv $(VENV_DIR))
	$(PYTHON_BIN) -m pip install --upgrade pip setuptools wheel

install: init
	$(PIP) install -r requirements.txt

start: start_lightpanda.sh
	chmod +x start_lightpanda.sh
	./start_lightpanda.sh

run: install
	$(PYTHON_BIN) main.py

stop:
	-pkill -f lightpanda

status:
	ps aux | grep lightpanda | grep -v grep || true

clean: stop
	rm -rf $(VENV_DIR)
