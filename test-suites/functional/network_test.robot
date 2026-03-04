*** Settings ***
Documentation    Network connectivity tests for the 8397 test board.
...
...              Tags:  no_power_control
...              Verifies network interfaces, DNS resolution, and basic connectivity.
Library          SSHLibrary
Library          RequestsLibrary
Resource         ../../resources/variables.resource
Resource         ../../resources/keywords.resource

Suite Setup      Windflex Suite Setup
Suite Teardown   Windflex Suite Teardown


*** Test Cases ***

TC-NET-001: Board Has Network Interface Up
    [Documentation]    Verify at least one network interface (excluding lo) is UP.
    [Tags]             no_power_control    network    smoke
    ${output}=         Execute SSH Command
    ...                ip link show | grep -E 'state UP' | grep -v 'lo:' | head -1
    Should Not Be Empty    ${output}
    ...                    msg=No network interface is UP on the board
    Log                Network interface UP: ${output}

TC-NET-002: Board IP Address Is Configured
    [Documentation]    Verify the board has an IP address assigned.
    [Tags]             no_power_control    network
    ${output}=         Execute SSH Command
    ...                ip -4 addr show | grep 'inet ' | grep -v '127.0.0.1' | awk '{print $2}' | head -1
    Should Not Be Empty    ${output}    msg=No IPv4 address found on board
    Log                Board IP: ${output}

TC-NET-003: Board Can Reach Default Gateway
    [Documentation]    Verify the board can ping its default gateway.
    [Tags]             no_power_control    network
    ${gw}=             Execute SSH Command
    ...                ip route | awk '/default/ {print $3}' | head -1
    Should Not Be Empty    ${gw}    msg=No default gateway found
    ${ping_output}=    Execute SSH Command
    ...                ping -c 3 -W 2 ${gw} && echo "reachable" || echo "unreachable"
    Should Contain     ${ping_output}    reachable
    ...                msg=Cannot reach default gateway ${gw}

TC-NET-004: DNS Resolution Works
    [Documentation]    Verify the board can resolve DNS names.
    [Tags]             no_power_control    network
    ${output}=         Execute SSH Command
    ...                nslookup github.com 2>&1 | grep -c 'Address' || getent hosts github.com | wc -l
    ${count}=          Convert To Integer    ${output}
    Should Be True     ${count} > 0    msg=DNS resolution failed on board

TC-NET-005: SSH Port Is Listening
    [Documentation]    Verify the SSH daemon is listening on the configured port.
    [Tags]             no_power_control    network    ssh
    ${output}=         Execute SSH Command
    ...                ss -tlnp | grep ':${BOARD_SSH_PORT}' | head -1
    Should Not Be Empty    ${output}
    ...                    msg=SSH port ${BOARD_SSH_PORT} is not listening
