*** Settings ***
Documentation     Shopping cart tests for SauceDemo (Swag Labs).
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
Add Multiple Products To Cart
    [Documentation]    Adding three products shows a badge count of 3.
    Add Product To Cart    sauce-labs-backpack
    Add Product To Cart    sauce-labs-bike-light
    Add Product To Cart    sauce-labs-bolt-t-shirt
    Cart Badge Should Show    3

Remove Product From Cart
    [Documentation]    Removing one of two products leaves a badge count of 1.
    Add Product To Cart    sauce-labs-backpack
    Add Product To Cart    sauce-labs-bike-light
    Cart Badge Should Show    2
    Click Button    css:[data-test="remove-sauce-labs-backpack"]
    Cart Badge Should Show    1
