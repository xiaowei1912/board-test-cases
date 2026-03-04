*** Settings ***
Documentation    SSH connectivity tests for the 8397 test board.
...
...              Tags:  no_power_control
...              These tests verify SSH access and basic command execution.
...              They run under both programmable and non-programmable power modes.
Library          SSHLibrary
Library          RequestsLibrary
Resource         ../../resources/variables.resource
Resource         ../../resources/keywords.resource

Suite Setup      Windflex Suite Setup
Suite Teardown   Windflex Suite Teardown


*** Test Cases ***

TC-SSH-001: Board SSH Is Accessible
    [Documentation]    Verify the board is reachable via SSH.
    [Tags]             no_power_control    smoke    connectivity
    ${accessible}=     Board SSH Is Accessible
    Should Be True     ${accessible}    msg=Board at ${BOARD_IP} is not accessible via SSH

TC-SSH-002: Execute Basic Command
    [Documentation]    Execute a simple echo command and verify the response.
    [Tags]             no_power_control    smoke
    ${output}=         Execute SSH Command    echo "windflex_test_ok"
    Should Contain     ${output}    windflex_test_ok

TC-SSH-003: Board Hostname Is Set
    [Documentation]    Verify the board has a non-empty hostname.
    [Tags]             no_power_control    smoke
    ${hostname}=       Execute SSH Command    hostname
    Should Not Be Empty    ${hostname}    msg=Board hostname is empty
    Log                Board hostname: ${hostname}

TC-SSH-004: Board Uptime Is Readable
    [Documentation]    Verify uptime command returns a valid string.
    [Tags]             no_power_control
    ${uptime}=         Execute SSH Command    uptime
    Should Not Be Empty    ${uptime}
    Log                Board uptime: ${uptime}

TC-SSH-005: Board Date Is Set
    [Documentation]    Verify the board date/time is reasonable (year >= 2020).
    [Tags]             no_power_control
    ${year}=           Execute SSH Command    date +%Y
    ${year_int}=       Convert To Integer    ${year}
    Should Be True     ${year_int} >= 2020    msg=Board date appears incorrect: year=${year}

TC-SSH-006: Root Filesystem Is Mounted Read-Write
    [Documentation]    Verify root filesystem is not read-only.
    [Tags]             no_power_control    filesystem
    ${output}=         Execute SSH Command
    ...                mount | grep ' on / ' | grep -q 'rw' && echo "rw" || echo "ro"
    Should Be Equal    ${output}    rw
    ...                msg=Root filesystem is mounted read-only

TC-SSH-007: SSH Reconnect After Disconnect
    [Documentation]    Verify we can reconnect to the board after closing the connection.
    [Tags]             no_power_control    resilience
    Close Board SSH Connection
    Open Board SSH Connection
    ${output}=         Execute SSH Command    echo "reconnected"
    Should Contain     ${output}    reconnected
