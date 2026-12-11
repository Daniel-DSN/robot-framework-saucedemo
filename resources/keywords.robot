*** Settings ***
Documentation     Shared keywords for the SauceDemo (Swag Labs) test suites.
...               Only the public demo credentials are used; nothing real.
Library           SeleniumLibrary
Library           Collections
Resource          variables.robot


*** Keywords ***
Open Swag Labs
    [Documentation]    Open the SauceDemo login page in Chrome.
    ...    Runs headless by default (variable ${HEADLESS}); pass
    ...    --variable HEADLESS:False on the command line to watch it run.
    ${options}=    Set Variable    add_argument("--no-sandbox");add_argument("--disable-dev-shm-usage");add_argument("--window-size=1920,1080")
    ${options}=    Run Keyword If    '${HEADLESS}' == 'True'
    ...    Set Variable    ${options};add_argument("--headless=new")
    ...    ELSE    Set Variable    ${options}
    Open Browser    ${BASE_URL}    ${BROWSER}    options=${options}
    Set Selenium Timeout    ${TIMEOUT}
    Wait Until Element Is Visible    css:[data-test="login-button"]

Login With Credentials
    [Documentation]    Fill in the login form and submit it.
    [Arguments]    ${username}    ${password}
    Input Text    css:[data-test="username"]    ${username}
    Input Text    css:[data-test="password"]    ${password}
    Click Button    css:[data-test="login-button"]

Login As Standard User
    [Documentation]    Log in with the public demo account standard_user.
    Login With Credentials    ${STANDARD_USER}    ${PASSWORD}
    Wait Until Element Is Visible    css:.inventory_list

Login Should Fail With Error
    [Documentation]    Log in with bad credentials and check the error message.
    [Arguments]    ${username}    ${password}    ${expected_error}
    Login With Credentials    ${username}    ${password}
    Wait Until Element Is Visible    css:[data-test="error"]
    Element Should Contain    css:[data-test="error"]    ${expected_error}

Logout
    [Documentation]    Log out through the burger menu.
    Click Button    id:react-burger-menu-btn
    Wait Until Element Is Visible    id:logout_sidebar_link
    Click Link    id:logout_sidebar_link
    Wait Until Element Is Visible    css:[data-test="login-button"]

Go To Inventory Page
    [Documentation]    Go back to the product list (requires a logged-in session).
    Go To    ${BASE_URL}/inventory.html
    Wait Until Element Is Visible    css:.inventory_list

Add Product To Cart
    [Documentation]    Click "Add to cart" for a product, e.g. sauce-labs-backpack.
    ...    Retries the click if it is lost while product images are still
    ...    loading and the layout shifts (common on shared CI runners).
    [Arguments]    ${product}
    Wait Until Element Is Visible    css:[data-test="add-to-cart-${product}"]
    FOR    ${attempt}    IN RANGE    3
        ${still_add}=    Run Keyword And Return Status
        ...    Element Should Be Visible    css:[data-test="add-to-cart-${product}"]
        IF    not ${still_add}    BREAK
        Click Button    css:[data-test="add-to-cart-${product}"]
        Sleep    0.5s
    END
    Wait Until Element Is Visible    css:[data-test="remove-${product}"]
    Wait Until Element Is Visible    css:[data-test="shopping-cart-badge"]

Get Cart Badge Count
    [Documentation]    Return the number shown on the cart badge (0 if the cart is empty).
    ${visible}=    Run Keyword And Return Status    Element Should Be Visible    css:[data-test="shopping-cart-badge"]
    IF    ${visible}
        ${count}=    Get Text    css:[data-test="shopping-cart-badge"]
        RETURN    ${count}
    ELSE
        RETURN    0
    END

Cart Badge Should Show
    [Documentation]    Check that the cart badge shows the expected number of items.
    [Arguments]    ${expected}
    ${count}=    Get Cart Badge Count
    Should Be Equal As Strings    ${count}    ${expected}

Go To Cart
    [Documentation]    Open the cart page.
    Click Link    css:[data-test="shopping-cart-link"]
    Wait Until Element Is Visible    css:.cart_list

Remove All Items From Cart
    [Documentation]    Empty the cart so tests stay independent of each other.
    Go To Cart
    FOR    ${index}    IN RANGE    10
        ${buttons}=    Get WebElements    css:.cart_item [data-test^="remove-"]
        ${count}=    Get Length    ${buttons}
        IF    ${count} == 0    BREAK
        Click Element    ${buttons}[0]
        Sleep    0.2s
    END

Checkout With Details
    [Documentation]    Fill in the checkout form and continue to the overview page.
    [Arguments]    ${first_name}=${FIRST_NAME}    ${last_name}=${LAST_NAME}    ${postal_code}=${POSTAL_CODE}
    Click Button    css:[data-test="checkout"]
    # NOTE: on this page the fields use camelCase data-test values
    # (firstName / lastName / postalCode) — the kebab-case variants
    # (first-name etc.) only exist as id attributes and match nothing here.
    ${form_visible}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    css:[data-test="firstName"]    30s
    IF    not ${form_visible}
        ${url}=    Get Location
        Capture Page Screenshot    ${OUTPUTDIR}/checkout-form-missing.png
        Fail    Checkout form did not appear after clicking checkout. Current URL: ${url}
    END
    Input Text    css:[data-test="firstName"]    ${first_name}
    Input Text    css:[data-test="lastName"]    ${last_name}
    Input Text    css:[data-test="postalCode"]    ${postal_code}
    Click Button    css:[data-test="continue"]
    Wait Until Element Is Visible    css:.summary_info

Get Product Prices
    [Documentation]    Return the visible product prices as a list of numbers.
    ${elements}=    Get WebElements    css:.inventory_item_price
    ${prices}=    Create List
    FOR    ${element}    IN    @{elements}
        ${text}=    Get Text    ${element}
        ${price}=    Evaluate    float("${text}".replace("$", ""))
        Append To List    ${prices}    ${price}
    END
    RETURN    ${prices}

Get Product Names
    [Documentation]    Return the visible product names as a list of strings.
    ${elements}=    Get WebElements    css:.inventory_item_name
    ${names}=    Create List
    FOR    ${element}    IN    @{elements}
        ${text}=    Get Text    ${element}
        Append To List    ${names}    ${text}
    END
    RETURN    ${names}

Prices Should Be Sorted Ascending
    [Documentation]    Check that a list of prices is sorted from low to high.
    [Arguments]    ${prices}
    ${sorted}=    Evaluate    sorted(${prices})
    Should Be Equal    ${prices}    ${sorted}
