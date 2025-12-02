from playwright.sync_api import sync_playwright


def run():
    """Connect to Lightpanda via CDP and run a sample browsing scenario."""

    with sync_playwright() as p:
        print("[INFO] Connecting to Lightpanda through the CDP endpoint...")

        try:
            browser = p.chromium.connect_over_cdp("ws://127.0.0.1:9222")
            context = browser.contexts[0]
            page = context.new_page()

            print("[INFO] Navigating to https://www.wikipedia.org/ ...")
            page.goto("https://www.wikipedia.org/")

            # Report the current page title and a few link targets.
            print(f"[RESULT] Page title: {page.title()}")
            links = page.locator("a").evaluate_all("els => els.map(e => e.href)")
            print(f"[RESULT] Extracted {len(links)} links total.")
            print(f"[RESULT] First 3 links: {links[:3]}")

            # Save a screenshot so we can verify a successful run.
            page.screenshot(path="bukti_sukses.png")
            print("[INFO] Screenshot saved to bukti_sukses.png")

            page.close()

        except Exception as exc:
            print(
                "[ERROR] Failed to connect to Lightpanda. "
                "Ensure it is running (`make start`) and listening on port 9222."
            )
            print(f"[ERROR] Exception: {exc}")


if __name__ == "__main__":
    run()
