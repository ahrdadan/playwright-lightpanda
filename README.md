# Lightpanda + Playwright (Python)

This project demonstrates how to use [Lightpanda](https://github.com/lightpanda-io/browser) as a lightweight browser backend for a Playwright Python client over the Chrome DevTools Protocol (CDP). The goal is a repeatable workflow that can run inside constrained hosting environments, such as cPanel, without touching the system-wide browser or requiring root privileges.

## Requirements

- A Linux shell (bash) with `curl`, `chmod`, and `ps` available.
- Python 3.13 or newer; this repository is configured via `pyproject.toml`.
- Network access to download the Lightpanda binary and to reach the target web site.

> Running this setup on cPanel strongly recommends doing the work inside your own project folder to avoid interfering with the shared hosting environment.

## Setup

Each command assumes you are inside the folder where this repository lives (the same directory that contains `main.py` and `start_lightpanda.sh`).

### 1. Prepare the directory

```bash
mkdir -p ~/mysite/automation
cd ~/mysite/automation
```

Copy this repository into that directory (via `git clone` or file upload) before continuing.

### 2. Create a Python virtual environment

```bash
python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip
```

You can run `make init` from this directory to create the venv and ensure pip is up to date.

### 3. Install Python dependencies

```bash
pip install -r requirements.txt
```

Or run `make install`, which activates the environment created by `make init` and installs the same requirements.

### 4. Download Lightpanda

```bash
curl -L -o lightpanda https://github.com/lightpanda-io/browser/releases/download/nightly/lightpanda-x86_64-linux
chmod +x lightpanda
```

The binary is a single executable and does not require additional system libraries.

### 5. Start the Lightpanda browser

Use the helper script to launch Lightpanda on `127.0.0.1:9222` and keep it running in the background:

```bash
make start
```

This runs `./start_lightpanda.sh`, which stops any stale process, launches Lightpanda with `nohup`, waits a couple of seconds for it to warm up, and captures the logs in `lightpanda.log`.

### 6. Run the Playwright script

With Lightpanda running, the Playwright client in `main.py` can connect over CDP. Use:

```bash
make run
```

That runs the script with the virtual environment’s Python interpreter and prints the title of `https://www.wikipedia.org/`, a sample set of links, and a screenshot saved as `bukti_sukses.png`.

### 7. Stop the browser

When you are done, stop Lightpanda with:

```bash
make stop
```

## Makefile targets

- `make init`: Create a virtual environment at `./venv` and upgrade pip.
- `make install`: Install the dependencies declared in `requirements.txt` (requires `make init`).
- `make start`: Run `start_lightpanda.sh` to launch the browser service.
- `make run`: Execute `main.py` using the virtual environment’s interpreter.
- `make stop`: Kill any running Lightpanda process.
- `make status`: Show the running Lightpanda process (if any).
- `make clean`: Kill Lightpanda and remove the virtual environment.

Each target is designed so you can invoke it directly once the repository files are in place. Combine `make start` and `make run` for a full browser-client cycle.

## Troubleshooting

- Inspect `lightpanda.log` if the browser fails to start.
- If the Playwright script cannot connect, ensure Lightpanda is still running (`make status`) and listening on port 9222.
- On cPanel, avoid running `playwright install` because the binary download is unnecessary when Lightpanda is the controller: it already exposes a CDP endpoint.

## Running with Docker

Build the image that bundles Lightpanda and the Playwright script:

```bash
docker build -t lightpanda-playwright .
```

Run it to start Lightpanda on `127.0.0.1:9222` and immediately execute `main.py`:

```bash
docker run --rm lightpanda-playwright
```

The container writes browser logs to `lightpanda.log` and exits after the Python script finishes. Inspect that log if the run fails or you need to validate the browser startup.

## Project structure highlights

- `main.py`: Illustrates a Playwright CDP flow that opens Wikipedia, collects links, and saves a screenshot.
- `start_lightpanda.sh`: Helper script that keeps Lightpanda running as a background service.
- `requirements.txt` & `pyproject.toml`: Declare the `playwright` dependency so tooling can install it consistently.
