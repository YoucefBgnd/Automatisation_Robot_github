*** Settings ***
Library           DataDriver    file=${CURDIR}${/}..${/}data${/}scenarios${/}EPW1_consentement_contact.csv    dialect=excel    encoding=UTF-8
Resource          ../resources/common.robot
Resource          ../resources/scenario_keywords.resource
Test Setup        Ouvrir Navigateur    ${URL_CONTACT}
Test Teardown     Finaliser Scenario Navigateur
Suite Teardown    Close All Browsers
Test Template     Executer Scenario CSV
Test Tags         EP-W1

*** Test Cases ***
Scenarios consentement depuis CSV
    Nominal    Exemple    initial    Test    Robot    Entreprise QA    4505550100    robot-test@example.invalid    Support Site web    Essai    Description

*** Keywords ***
Executer Scenario CSV
    [Arguments]    ${type_scenario}    ${scenario}    ${action}    ${nom}    ${prenom}    ${entreprise}    ${telephone}    ${email}    ${departement}    ${sujet}    ${description}
    Verifier Scenario Consentement    ${type_scenario}    ${scenario}    ${action}    ${nom}    ${prenom}    ${entreprise}    ${telephone}    ${email}    ${departement}    ${sujet}    ${description}
