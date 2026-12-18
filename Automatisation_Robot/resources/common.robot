*** Settings ***
Library    SeleniumLibrary
Library    DateTime

*** Variables ***
${BROWSER}         chrome
${HEADLESS}        ${False}
${BASE_URL}        %{BASE_URL=http://localhost:8085/}
${URL_ACCUEIL}     ${BASE_URL}
${URL_CONTACT}     ${BASE_URL}contact.html
${URL_CALC}        ${BASE_URL}calculateur/
${TIMEOUT}         10s

*** Keywords ***
Ouvrir Navigateur
    [Arguments]    ${url}=${BASE_URL}
    IF    '${BROWSER}' == 'chrome'
        ${options}=    Evaluate    __import__('selenium.webdriver', fromlist=['ChromeOptions']).ChromeOptions()
        Evaluate    setattr($options, 'browser_version', 'stable')
        IF    ${HEADLESS}
            Call Method    ${options}    add_argument    --headless=new
        END
    ELSE IF    '${BROWSER}' == 'edge'
        ${options}=    Evaluate    __import__('selenium.webdriver', fromlist=['EdgeOptions']).EdgeOptions()
        Evaluate    setattr($options, 'browser_version', 'stable')
        IF    ${HEADLESS}
            Call Method    ${options}    add_argument    --headless=new
        END
    ELSE IF    '${BROWSER}' == 'firefox'
        ${options}=    Evaluate    __import__('selenium.webdriver', fromlist=['FirefoxOptions']).FirefoxOptions()
        Evaluate    setattr($options, 'browser_version', 'stable')
        IF    ${HEADLESS}
            Call Method    ${options}    add_argument    -headless
        END
    ELSE
        Fail    Navigateur non pris en charge : ${BROWSER}. Valeurs autorisées : chrome, edge, firefox.
    END
    Open Browser    ${url}    ${BROWSER}    options=${options}
    Maximize Browser Window
    Set Selenium Timeout    ${TIMEOUT}
    Set Selenium Speed    0.4s

Finaliser Scenario Navigateur
    IF    '${TEST STATUS}' == 'FAIL'
        Capture Page Screenshot    ${OUTPUT DIR}${/}echec-${TEST NAME}.png
    END
    Sleep    1s
    Close All Browsers

Refuser Les Temoins Si Presents
    ${present}=    Run Keyword And Return Status
    ...    Wait Until Element Is Visible    xpath=//*[contains(normalize-space(.),'Tout refuser')]    3s
    IF    ${present}
        Click Element    xpath=(//*[self::button or self::a][contains(normalize-space(.),'Tout refuser')])[1]
    END
