*** Settings ***
Library    SeleniumLibrary
Resource    ../../Resource/App.resource
Resource    ../../Resource/Customers.resource

Suite Setup    Initial Setup
Suite Teardown
Test Setup
Test Teardown

*** Variables ***
${URL}    https://marmelab.com/react-admin-demo/#/login

*** Test Cases ***
Add New Customers
    Add Customers    ${USERS}
    Verify Customers Are Added    ${USERS}
    
Update Existing Customers
    Update Customer By Row  

Log Table Data
    Log Customer Table Data
    
Get Total Spending
    Get Total Spending From Table
    
Analyze Spending Thresholds 
    Analyze User Spending
    
*** Keywords ***
Initial Setup
    Launch Browser    ${URL}
    Login User
    ${users}    Get Users
    Set Suite Variable    ${USERS}