# SauceDemo UI Tests — Robot Framework + Selenium

A small, real test automation project: 8 end-to-end tests for
[SauceDemo](https://www.saucedemo.com) (Swag Labs), the public demo store
used to practice test automation.

## What this proves

- **Robot Framework** with **SeleniumLibrary**: keyword-driven tests, shared
  keywords in `resources/`, one suite per area (`login`, `cart`, `checkout`,
  `sorting`).
- **Robust locators**: `data-test` attributes instead of fragile XPath, and
  **explicit waits** (`Wait Until Element Is Visible`) instead of long sleeps.
- **Test isolation**: each cart/checkout test empties the cart in teardown,
  so tests do not depend on each other's state.
- **CI**: GitHub Actions runs the whole suite in headless Chrome on every push.

The only credentials used are SauceDemo's own public demo accounts
(`standard_user` / `secret_sauce`). No real credentials anywhere.

## Project structure

```
robot-demo/
├── requirements.txt            # Robot Framework, SeleniumLibrary, Selenium
├── resources/
│   ├── variables.robot         # URLs, users, timeouts, checkout data
│   └── keywords.robot          # Reusable keywords (login, cart, checkout, sorting)
├── tests/
│   ├── login.robot             # Valid login, wrong password, locked-out user
│   ├── cart.robot              # Add products, remove a product
│   ├── checkout.robot          # Full checkout until the confirmation page
│   └── sorting.robot           # Sort by price (low to high) and by name (A to Z)
└── .github/workflows/ci.yml    # CI: headless Chrome on every push
```

## Install

```bash
python -m venv .venv
source .venv/bin/activate        # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

ChromeDriver is handled automatically by Selenium Manager (built into
Selenium 4.6+). Just have Google Chrome installed.

## Run the tests

```bash
# Full suite, headless (default)
robot --outputdir results tests/

# Watch the browser while it runs
robot --outputdir results --variable HEADLESS:False tests/

# A single suite
robot --outputdir results tests/login.robot

# Check the syntax without running anything
robot --dryrun tests/
```

Results (HTML report, log and XML) land in `results/`. Open
`results/report.html` to see what passed.

## The 8 tests

| Suite | Test | What it checks |
|---|---|---|
| login | Valid Login With Standard User | Login lands on the product list; logout works |
| login | Login With Wrong Password Shows Error | Wrong password shows the error message |
| login | Locked Out User Shows Error | `locked_out_user` cannot log in |
| cart | Add Multiple Products To Cart | Badge shows 3 after adding 3 products |
| cart | Remove Product From Cart | Badge drops from 2 to 1 after removing one |
| checkout | Complete Checkout Successfully | Full flow ends on "Thank you for your order!" and the cart is empty |
| sorting | Sort Products By Price Low To High | Prices are in ascending order after sorting |
| sorting | Sort Products By Name A To Z | Names are in alphabetical order after sorting |

## Why this project exists

It is the hands-on proof behind a Tester (Python / Robot Framework)
application: it shows real Selenium practice — locators, waits, page flows
and CI — on top of an existing pytest and GitHub Actions background.
