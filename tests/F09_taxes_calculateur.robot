*** Settings ***
Library           DataDriver    file=${CURDIR}${/}..${/}data${/}scenarios${/}F09_taxes_100_dollars.csv    dialect=excel    encoding=UTF-8
Resource          ../resources/common.robot
Resource          ../resources/scenario_keywords.resource
Test Setup        Ouvrir Navigateur    ${URL_CALC}
Test Teardown     Finaliser Scenario Navigateur
Suite Teardown    Close All Browsers
Test Template     Executer Scenario CSV
Test Tags         F-09    EP-06    P1

*** Test Cases ***
Scenarios calcul taxes depuis CSV
    Nominal    Exemple    100,00    5,00    9,98    114,98

*** Keywords ***
Executer Scenario CSV
    [Arguments]    ${type_scenario}    ${scenario}    ${montant}    ${tps}    ${tvq}    ${total}
    Verifier Scenario Taxes    ${type_scenario}    ${scenario}    ${montant}    ${tps}    ${tvq}    ${total}
