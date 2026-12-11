*** Settings ***
Documentation     Checkout tests for SauceDemo (Swag Labs).
Resource          ../resources/keywords.robot
Suite Setup       Open Swag Labs And Login
Suite Teardown    Close Browser
Test Setup        Go To Inventory Page
Test Teardown     Remove All Items From Cart


*** Keywords ***
Open Swag Labs And Login
    [Documentation]    Shared setup: open the site and log in once per suite.
    Open Swag Labs
    Login As Standard User


*** Test Cases ***
Complete Checkout Successfully
    [Documentation]    A full checkout ends on the confirmation page and empties the cart.
    Add Product To Cart    sauce-labs-backpack
    Add Product To Cart    sauce-labs-bike-light
    Go To Cart
    Checkout With Details
    Page Should Contain    Checkout: Overview
    Click Button    css:[data-test="finish"]
    Wait Until Element Is Visible    css:[data-test="complete-header"]
    Element Text Should Be    css:[data-test="complete-header"]    Thank you for your order!
    Page Should Not Contain Element    css:[data-test="shopping-cart-badge"]
