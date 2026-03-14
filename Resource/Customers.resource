*** Settings ***
Library    SeleniumLibrary
Variables    ../Variables/customers.py
Library    ../Libraries/CommonLibrary.py
Resource    App.resource

*** Keywords ***
Add Customers
    [Arguments]    ${users_list}
    FOR    ${user}    IN    @{users_list}[:5]    
        Navigate Button    Customers 
        Open Create Modal
        Fill Customer Form    ${user}
        Click Button    ${customers_btn_save}
        Wait Until Element Is Visible    //div[text()="Customer created"]
    END

Verify Customers Are Added
    [Arguments]    ${users_list}
    FOR    ${user}    IN    @{users_list}[:5]
        Verify If Customer Is Added In The Table    ${user}
    END

Update Customer By Row
    ${row}    Set Variable    6
    FOR    ${user}    IN    @{USERS}[5:10]
        Navigate Button    Customers
        Wait Until Element Is Visible    (//tbody//tr)[${row}]//td[2]
        Click Element    (//tbody//tr)[${row}]//td[2]
        Wait Until Element Is Visible    ${customers_txt_first_name}
        Fill Customer Form    ${user}
        Click Button    ${customers_btn_save}
        Wait Until Element Is Visible    //div[contains(.,"Customer")]    10s
        Verify Customer Identity Details By Row    ${row}    ${user}
        ${row}    Evaluate    ${row} + 1
    END

Log Customer Table Data
    Navigate Button    Customers
    ${rows}    Get WebElements    //tbody//tr
    FOR    ${i}    ${row}    IN ENUMERATE    @{rows}    start=1
        ${name}    Get Text    (//tbody//tr)[${i}]//td[2]
        ${name}    Clean Text    ${name}
        ${last_seen}    Get Text    (//tbody//tr)[${i}]//td[3]
        ${orders}    Get Text    (//tbody//tr)[${i}]//td[4]
        ${total_spent}    Get Text    (//tbody//tr)[${i}]//td[5]
        ${latest_purchase}    Get Text    (//tbody//tr)[${i}]//td[6]
        
        ${svg_attr}    Get Element Attribute    (//tbody//tr)[${i}]//td[7]//*[name()="svg"]    data-testid
        ${news}    Set Variable If    '${svg_attr}' == 'CheckIcon'    Yes    No
        
        ${segment_elems}    Get WebElements    (//tbody//tr)[${i}]//td[8]//span
        ${seg_list}    Create List
        FOR    ${seg}    IN    @{segment_elems}
            ${text}    Get Text    ${seg}
            ${seg_list}    Evaluate    ${seg_list} + ["${text}"]
        END
        ${segments}    Evaluate    ", ".join(${seg_list})
        
        Log To Console    \n======== User ${i} ========
        Log To Console    Name: ${name}
        Log To Console    Last Seen: ${last_seen}
        Log To Console    Orders: ${orders}
        Log To Console    Total Spent: ${total_spent}
        
        IF    '${latest_purchase}' != ''
            Log To Console    Latest Purchase: ${latest_purchase}
        END
        
        Log To Console    News: ${news}
        
        IF    '${segments}' != ''
            Log To Console    Segments: ${segments}
        END
    END

Get Total Spending From Table
    Navigate Button    Customers
    ${rows}    Get WebElements    //tbody//tr
    ${total}    Set Variable    0

    Log To Console    \n======= Customer Spending =======

    FOR    ${i}    ${row}    IN ENUMERATE    @{rows}    start=1
        ${name}    Get Text    (//tbody//tr)[${i}]//td[2]
        ${name}    Clean Text    ${name}

        ${value}    Get Text    (//tbody//tr)[${i}]//td[5]
        ${value_clean}    Evaluate    float("${value}".replace("$","").replace(",",""))

        ${total}    Evaluate    ${total} + ${value_clean}

        IF    ${value_clean} > 0
            Log To Console    ${i}. ${name} : ${value}
        END
    END

    ${total_str}    Evaluate    f"{${total}:,.2f}".replace(".00", "")

    Log To Console    \n================================
    Log To Console    Total spending: $${total_str}
    Log To Console    ================================

    RETURN    ${total_str}

Analyze User Spending
    Navigate Button    Customers
    ${spent_cell}    Get WebElements    //tbody//tr/td[5]
    ${total}    Set Variable    0
    FOR    ${cell}    IN    @{spent_cell}
        ${value}    Get Text    ${cell}
        ${value}    Evaluate    float("${value}".replace("$","").replace(",",""))
        ${total}    Evaluate    ${total} + ${value}
    END
    ${total_str}    Evaluate    f"{${total}:,.2f}".replace(".00", "")

    IF    ${total} < 3500
        Fail   FAIL: Total Spending ($${total_str}) is below minimum threshold ($3,500)
    ELSE
        Pass Execution    PASS: Total Spending ($${total_str}) meets minimum threshold ($3,500)
    END

Open Create Modal
    Click Element    //a[text()="Create"]
    Wait Until Element Is Visible    //h6[/descendant::span[text()="Create Customer"]]    4s

Fill Customer Form
    [Arguments]    ${user}
    Clear Then Input Text    ${customers_txt_first_name}        ${user['first_name']}
    Clear Then Input Text    ${customers_txt_last_name}         ${user['last_name']}
    Clear Then Input Text    ${customers_txt_email}             ${user['email']}
    Input Text   ${customers_txt_birthday}          ${user['birthday']}
    Clear Then Input Text    ${customers_txt_address}           ${user['address']['street']} ${user['address']['suite']}
    Clear Then Input Text    ${customers_txt_city}              ${user['address']['city']}
    Clear Then Input Text    ${customers_txt_stateAbbr}         ${user['address']['stateAbbr']}
    Clear Then Input Text    ${customers_txt_zipcode}           ${user['address']['zipcode']}
    Clear Then Input Text    ${customers_txt_password}          ${user['password']}
    Clear Then Input Text    ${customers_txt_confirm_password}  ${user['password']}

Clear Then Input Text
    [Arguments]    ${locator}    ${text}
    Click Element    ${locator}
    Press Keys    ${locator}    CTRL+a    BACKSPACE
    Input Text    ${locator}    ${text}

Verify If Customer Is Added In The Table
    [Arguments]    ${user}
    ${user_row}    Get Customer Row    ${user}
    Should Not Be Equal As Strings    None    ${user_row}

Get Customer Row
    [Arguments]    ${user}
    Navigate Button    Customers
    ${web_elemss}    Get WebElements     //tbody//tr
    FOR    ${i}    ${elem}    IN ENUMERATE  @{web_elemss}     
        ${name}    Get Text    ((//tbody//tr)[${i+1}]//td)[2]
        ${name}    Clean Text    ${name}
        Return From Keyword If    "${user['first_name']} ${user['last_name']}" == "${name}"    ${i+1}        
    END
    RETURN    None

Verify Customer Identity Details By Row
       [Arguments]    ${row}    ${user}
        Navigate Button    Customers
        Wait Until Element Is Visible    (//tbody//tr)[${row}]//td[2]
        Click Element    (//tbody//tr)[${row}]//td[2]
        Wait Until Element Is Visible    ${customers_txt_first_name}
        Verify Customer Form Fields    ${user}
        ${row}    Evaluate    ${row} + 1

Verify Customer Identity Details
    [Arguments]    ${user}
    Navigate Button    Customers
    ${user_row}    Get Customer Row    ${user}
    Wait Until Element Is Visible   (//tbody//tr)[${user_row}]//td[2]
    Click Element    (//tbody//tr)[${user_row}]//td[2]
    Wait Until Element Is Visible    ${customers_txt_first_name}
    Verify Customer Form Fields    ${user}

Verify Customer Form Fields
    [Arguments]    ${user}
    ${locators}    Create List       
    ...    ${customers_txt_first_name}    ${customers_txt_last_name}    ${customers_txt_email}    
    ...    ${customers_txt_birthday}    ${customers_txt_address}    ${customers_txt_city}    ${customers_txt_stateAbbr}    
    ...    ${customers_txt_zipcode}    ${customers_txt_password}    ${customers_txt_confirm_password}
    
    ${expected_values}    Create List    ${user['first_name']}    ${user['last_name']}    ${user['email']}    
    ...    ${user['birthday']}    ${user['address']['street']} ${user['address']['suite']}    
    ...    ${user['address']['city']}    ${user['address']['stateAbbr']}    ${user['address']['zipcode']}    
    ...    ${user['password']}    ${user['password']}

    FOR    ${i}    ${locator}    IN ENUMERATE    @{locators}
        Mouse Over    ${locator}
        ${value_text}    Get Value    ${locator}
        IF    '${locator}'=='${customers_txt_birthday}'
            ${value_text}    Format Birthday    ${value_text}
        END
        Should Be Equal As Strings    ${expected_values[${i}]}    ${value_text}
    END

Format Birthday
    [Arguments]    ${date}
    ${formatted}    Evaluate    "/".join("${date}".split("-")[1:]+["${date}".split("-")[0]])
    RETURN    ${formatted}

Get Customer Spending
    [Arguments]    ${user}
    ${rows}    Get WebElements    //tbody//tr
    FOR    ${i}    ${row}    IN ENUMERATE    @{rows}
        ${name}    Get Text    ((//tbody//tr)[${i+1}]//td)[2]
        ${name}    Clean Text    ${name}
        IF    "${name}" == "${user['first_name']} ${user['last_name']}" 
            ${spending}    Get Text    ((//tbody//tr)[${i+1}]//td)[5]
            ${spending}    Clean Text    ${spending}
            RETURN    ${spending}
        END
    END
    RETURN    0

Clean Text 
    [Arguments]    ${text}
    IF    "\\n" in """${text}"""
        ${text}    Evaluate    """${text}""".replace("\\n","")[1:]
    END
    Return From Keyword    ${text}