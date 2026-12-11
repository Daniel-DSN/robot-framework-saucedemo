*** Settings ***
Documentation     Product sorting tests for SauceDemo (Swag Labs).
Resource          ../resources/keywords.robot
Suite Setup       Open Swag Labs And Login
Suite Teardown    Close Browser
Test Setup        Go To Inventory Page


*** Keywords ***
Open Swag Labs And Login
    [Documentation]    Shared setup: open the site and log in once per suite.
    Open Swag Labs
    Login As Standard User


*** Test Cases ***
Sort Products By Price Low To High
    [Documentation]    Sorting by price (low to high) lists the cheapest product first.
    Select From List By Value    css:[data-test="product-sort-container"]    lohi
    Sleep    0.5s    # Let React re-render the product list after sorting.
    ${prices}=    Get Product Prices
    Prices Should Be Sorted Ascending    ${prices}

Sort Products By Name A To Z
    [Documentation]    Sorting by name (A to Z) lists the products alphabetically.
    Select From List By Value    css:[data-test="product-sort-container"]    az
    Sleep    0.5s    # Let React re-render the product list after sorting.
    ${names}=    Get Product Names
    ${sorted}=    Evaluate    sorted(${names})
    Should Be Equal    ${names}    ${sorted}
