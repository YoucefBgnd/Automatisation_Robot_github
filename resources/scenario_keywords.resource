*** Settings ***
Resource    common.robot

*** Keywords ***
Annoncer Le Scenario
    [Arguments]    ${type_scenario}    ${scenario}
    Log To Console    \n[${type_scenario}] ${scenario}
    Log    Exécution du scénario ${type_scenario}: ${scenario}
    Sleep    0.5s

Verifier Scenario Consentement
    [Arguments]    ${type_scenario}    ${scenario}    ${action}    ${nom}    ${prenom}    ${entreprise}    ${telephone}    ${email}    ${departement}    ${sujet}    ${description}
    ${bouton}=    Set Variable    id=contactSubmitBtn
    ${alerte}=    Set Variable    id=contactConsentError
    Annoncer Le Scenario    ${type_scenario}    ${scenario}
    Refuser Les Temoins Si Presents
    IF    '${action}' == 'initial'
        Checkbox Should Not Be Selected    id=ticketConsent
        Element Should Be Disabled    ${bouton}
        Element Should Not Be Visible    ${alerte}
    ELSE IF    '${action}' == 'envoyer_test'
        Click Element    xpath=//label[@for='ticketConsent']
        Checkbox Should Be Selected    id=ticketConsent
        Element Should Be Enabled    ${bouton}
        Element Should Not Be Visible    ${alerte}
        ${horodatage}=    Get Current Date    result_format=%Y%m%d-%H%M%S-%f
        ${sujet_unique}=    Set Variable    [AUTO][${BROWSER}] ${horodatage}
        Click Button    ${bouton}
        Switch Window    NEW    15s
        Wait Until Element Is Visible    name=nom    20s
        Input Text    name=nom    ${nom}
        Input Text    name=prenom    ${prenom}
        Input Text    name=entreprise    ${entreprise}
        Input Text    name=telephone    ${telephone}
        Input Text    name=email    ${email}
        Select From List By Label    css=select    ${departement}
        Input Text    xpath=//input[@placeholder='Sujet']    ${sujet_unique}
        Input Text    xpath=//textarea[@name='description']    ${description}
        Textfield Value Should Be    name=nom    ${nom}
        Textfield Value Should Be    name=prenom    ${prenom}
        Textfield Value Should Be    name=entreprise    ${entreprise}
        Textfield Value Should Be    name=telephone    ${telephone}
        Textfield Value Should Be    name=email    ${email}
        List Selection Should Be    css=select    ${departement}
        Textfield Value Should Be    xpath=//input[@placeholder='Sujet']    ${sujet_unique}
        ${description_remplie}=    Execute Javascript    return document.querySelector('textarea[name="description"]').value;
        Should Be Equal    ${description_remplie}    ${description}
        Scroll Element Into View    xpath=//button[normalize-space(.)='Envoyer']
        Click Button    Envoyer
        Wait Until Element Is Visible    css=.swal2-popup    30s
        ${confirmation}=    Execute Javascript    return document.querySelector('.swal2-popup').textContent.trim();
        Should Contain    ${confirmation}    Votre demande est bien envoyée
    ELSE IF    '${action}' == 'validation_donnees'
        Click Element    xpath=//label[@for='ticketConsent']
        Checkbox Should Be Selected    id=ticketConsent
        Element Should Be Enabled    ${bouton}
        Click Button    ${bouton}
        Switch Window    NEW    15s
        Wait Until Element Is Visible    name=nom    20s
        Input Text    name=nom    ${nom}
        Input Text    name=prenom    ${prenom}
        Input Text    name=entreprise    ${entreprise}
        Input Text    name=telephone    ${telephone}
        Input Text    name=email    ${email}
        Select From List By Label    css=select    ${departement}
        Input Text    xpath=//input[@placeholder='Sujet']    ${sujet}
        Input Text    xpath=//textarea[@name='description']    ${description}
        Click Element    xpath=//input[@placeholder='Sujet']
        Wait Until Page Contains    Email invalide
        Page Should Contain    Email invalide
        Press Keys    name=email    CTRL+A    BACKSPACE
        Textfield Value Should Be    name=email    ${EMPTY}
        Click Element    xpath=//input[@placeholder='Sujet']
        Wait Until Page Contains    Email est obligatoire
        Page Should Contain    Email est obligatoire
    ELSE IF    '${action}' == 'retirer_consentement'
        Click Element    xpath=//label[@for='ticketConsent']
        Checkbox Should Be Selected    id=ticketConsent
        Element Should Be Enabled    ${bouton}
        Click Element    xpath=//label[@for='ticketConsent']
        Checkbox Should Not Be Selected    id=ticketConsent
        Element Should Be Disabled    ${bouton}
    ELSE
        Fail    Action de consentement inconnue: ${action}
    END

Verifier Scenario Taxes
    [Arguments]    ${type_scenario}    ${scenario}    ${montant}    ${tps}    ${tvq}    ${total}
    Annoncer Le Scenario    ${type_scenario}    ${scenario}
    ${tuile}=    Set Variable    xpath=//button[contains(@class,'tile')][.//*[contains(@class,'tile-name')][normalize-space(.)='Taxes TPS TVQ']]
    ${avant}=    Set Variable    xpath=//label[.//*[contains(@class,'field-label')][normalize-space(.)='Avant taxes']]//input
    ${champ_tps}=    Set Variable    xpath=//label[.//*[contains(@class,'field-label')][starts-with(normalize-space(.),'TPS')]]//input
    ${champ_tvq}=    Set Variable    xpath=//label[.//*[contains(@class,'field-label')][starts-with(normalize-space(.),'TVQ')]]//input
    ${apres}=    Set Variable    xpath=//label[.//*[contains(@class,'field-label')][normalize-space(.)='Après taxes']]//input
    Wait Until Element Is Visible    ${tuile}
    Click Element    ${tuile}
    Wait Until Element Is Visible    ${avant}
    Input Text    ${avant}    ${montant}
    Textfield Value Should Be    ${avant}    ${montant}
    Wait Until Keyword Succeeds    10s    200ms    Textfield Value Should Be    ${champ_tps}    ${tps}
    Wait Until Keyword Succeeds    10s    200ms    Textfield Value Should Be    ${champ_tvq}    ${tvq}
    Wait Until Keyword Succeeds    10s    200ms    Textfield Value Should Be    ${apres}    ${total}
