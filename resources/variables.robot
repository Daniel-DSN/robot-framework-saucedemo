*** Variables ***
# Base settings. HEADLESS=True by default so the suite runs in CI;
# run locally with --variable HEADLESS:False to watch the browser.
${BASE_URL}         https://www.saucedemo.com
${BROWSER}          Chrome
${HEADLESS}         True
${TIMEOUT}          20s

# Public demo credentials from SauceDemo itself (standard_user / secret_sauce).
# These are demo accounts, not real credentials.
${STANDARD_USER}    standard_user
${LOCKED_USER}      locked_out_user
${PASSWORD}         secret_sauce

# Data used in the checkout form.
${FIRST_NAME}       Daniel
${LAST_NAME}        Silva
${POSTAL_CODE}      70000-000
