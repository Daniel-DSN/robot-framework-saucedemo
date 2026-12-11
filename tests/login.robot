*** Settings ***
Documentation     Login tests for SauceDemo (Swag Labs).
Resource          ../resources/keywords.robot
Suite Setup       Open Swag Labs
Suite Teardown    Close Browser


*** Test Cases ***
Valid Login With Standard User
    [Documentation]    A valid demo login lands on the product list.
    ...    The logout at the end is part of this test: it also proves
    ...    the logout flow and leaves the login page ready for the next test.
    Login As Standard User
    Location Should Be    ${BASE_URL}/inventory.html
    Logout

Login With Wrong Password Shows Error
    [Documentation]    A wrong password shows a clear error and stays on the login page.
    Login Should Fail With Error    ${STANDARD_USER}    wrong_password    Username and password do not match

Locked Out User Shows Error
    [Documentation]    A locked-out demo user cannot log in.
    Login Should Fail With Error    ${LOCKED_USER}    ${PASSWORD}    Sorry, this user has been locked out
