*** Settings ***
Library    SeleniumLibrary
Variables    ../Variables/common.py
Variables    ../Variables/loginpage.py
Library    ../Libraries/CommonLibrary.py

*** Variables ***
@{sales_submenu}    Orders    Invoices
@{catalog_submenu}    Posters    Categories
@{customers_submenu}    Customers    Segments
&{MENU}    Sales=${sales_submenu}    Catalog=${catalog_submenu}    Customers=${customers_submenu}   
@{USERS}

*** Keywords ***
Login User
    [Arguments]
    Input Username    demo
    Input Password    demo
    Capture Page Screenshot
    Click Button    ${login_btn_submit}
    Wait Until Element Is Visible    ${main_content}  

Launch Browser
    [Arguments]    ${url}
    ${options}    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys
    ${prefs}    Create Dictionary    credentials_enable_service=${False}    profile.password_manager_enabled=${False}
    Call Method    ${options}    add_experimental_option    prefs    ${prefs}
    Open Browser    ${url}    chrome    options=${options}
    Maximize Browser Window
    Wait Until Element Is Visible    ${login_txt_username}

Input Username
    [Arguments]    ${text}
    Input Text     ${login_txt_username}   ${text}

Input Password
    [Arguments]    ${text}
    Click Element    ${login_txt_password}
    Input Text     ${login_txt_password}   ${text}

Get Parent Menu
    [Arguments]    ${sub_menu}
    FOR    ${key}    IN    @{MENU.keys()}
        Return From Keyword If     "${sub_menu}" in ${MENU["${key}"]}     //li[descendant::p[text()="${key}"]]
    END
    RETURN    ${None}

Navigate Button
    [Arguments]    ${sub_menu}
    ${sub_menu_loc}    Set Variable   //a[descendant::p[text()="${sub_menu}"]]  
    ${status}    Run Keyword And Return Status   Element Should Be Visible    ${sub_menu_loc} 
    IF    not ${status}
        ${parent_menu}    Get Parent Menu    ${sub_menu}
        Click Element    ${parent_menu}
        Wait Until Element Is Visible    ${sub_menu_loc} 
    END
    Click Element    ${sub_menu_loc}
    Wait Until Element Is Visible  //h6[.//span[text()="${sub_menu}"]]    
    Run Keyword If    "${sub_menu}"=="Customers"
    ...    Sleep     5s