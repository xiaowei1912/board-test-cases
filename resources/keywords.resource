*** Settings ***
Documentation    Reusable keywords for Windflex test suites.
Library          SSHLibrary
Library          RequestsLibrary
Library          Collections
Library          String
Resource         variables.resource


*** Keywords ***

# ===========================================================================
# SSH Keywords
# ===========================================================================

Open Board SSH Connection
    [Documentation]    Open SSH connection to the test board.
    [Arguments]        ${host}=${BOARD_IP}    ${port}=${BOARD_SSH_PORT}
    ...                ${user}=${BOARD_SSH_USER}    ${key}=${BOARD_SSH_KEY}
    ...                ${timeout}=${BOARD_SSH_TIMEOUT}
    Open Connection    ${host}    port=${port}    timeout=${timeout}
    Login With Public Key    ${user}    ${key}

Close Board SSH Connection
    [Documentation]    Close all SSH connections.
    Close All Connections

Execute SSH Command
    [Documentation]    Execute a command on the board and return stdout.
    [Arguments]        ${command}    ${timeout}=60    ${expected_rc}=0
    ${stdout}    ${stderr}    ${rc}=    Execute Command    ${command}
    ...    return_stdout=True    return_stderr=True    return_rc=True
    IF    ${rc} != ${expected_rc}
        Fail    Command '${command}' exited with code ${rc} (expected ${expected_rc}).\nSTDOUT: ${stdout}\nSTDERR: ${stderr}
    END
    RETURN    ${stdout}

Board SSH Is Accessible
    [Documentation]    Return True if the board is reachable via SSH.
    ${status}=    Run Keyword And Return Status
    ...    Open Board SSH Connection
    IF    ${status}
        Close Board SSH Connection
    END
    RETURN    ${status}

Wait Until Board SSH Accessible
    [Documentation]    Poll SSH connectivity until the board is reachable.
    [Arguments]        ${retries}=${SSH_RETRY_COUNT}    ${delay}=${SSH_RETRY_DELAY}
    Wait Until Keyword Succeeds    ${retries}x    ${delay}
    ...    Open Board SSH Connection
    Log    Board SSH is accessible

# ===========================================================================
# Process Keywords
# ===========================================================================

Get Process PID
    [Documentation]    Return the PID of a named process, or FAIL if not running.
    [Arguments]        ${process_name}
    ${pid}=    Execute SSH Command    pidof ${process_name} || echo "not_running"
    Should Not Be Equal    ${pid}    not_running
    ...    msg=Process '${process_name}' is not running
    RETURN    ${pid}

Process Is Running
    [Documentation]    Return True if the process is running.
    [Arguments]        ${process_name}
    ${status}=    Run Keyword And Return Status    Get Process PID    ${process_name}
    RETURN    ${status}

Verify Process Stable
    [Documentation]    Check that a process keeps the same PID over a wait period.
    [Arguments]        ${process_name}    ${wait}=${PROCESS_PID_STABLE_WAIT}
    ${pid1}=    Get Process PID    ${process_name}
    Log    Initial PID for '${process_name}': ${pid1}
    Sleep    ${wait}    Waiting to observe process stability
    ${pid2}=    Get Process PID    ${process_name}
    Log    Final PID for '${process_name}': ${pid2}
    Should Be Equal As Strings    ${pid1}    ${pid2}
    ...    msg=Process '${process_name}' restarted (PID: ${pid1} -> ${pid2})    values=False
    Log    Process '${process_name}' is stable with PID ${pid1}

# ===========================================================================
# Hardware Service API Keywords
# ===========================================================================

Create Hardware Service Session
    [Documentation]    Create an HTTP session for the hardware service API.
    Create Session    hw_service    ${HARDWARE_SERVICE}    verify=False

Get Hardware Service Health
    [Documentation]    Verify hardware service is reachable and healthy.
    ${resp}=    GET On Session    hw_service    /api/v1/health
    Should Be Equal As Integers    ${resp.status_code}    200
    ${body}=    Set Variable    ${resp.json()}
    Should Be Equal    ${body}[status]    ok
    RETURN    ${body}

Get Power Capability
    [Documentation]    Return the current power capability from the hardware service.
    ${resp}=    GET On Session    hw_service    /api/v1/power/capability
    Should Be Equal As Integers    ${resp.status_code}    200
    RETURN    ${resp.json()}

Execute On Board Via API
    [Documentation]    Execute a shell command on the board via hardware service API.
    [Arguments]        ${command}    ${timeout}=60
    ${payload}=    Create Dictionary    command=${command}    timeout=${timeout}
    ${resp}=    POST On Session    hw_service    /api/v1/ssh/exec    json=${payload}
    Should Be Equal As Integers    ${resp.status_code}    200
    ${body}=    Set Variable    ${resp.json()}
    RETURN    ${body}

# ===========================================================================
# Network Keywords
# ===========================================================================

Ping Board
    [Documentation]    Ping the board from the test runner (requires ping on Jenkins agent).
    [Arguments]        ${host}=${BOARD_IP}    ${count}=3
    ${rc}=    Run And Return Rc    ping -c ${count} -W 2 ${host}
    RETURN    ${rc} == 0

# ===========================================================================
# Suite Setup / Teardown Helpers
# ===========================================================================

Windflex Suite Setup
    [Documentation]    Standard suite setup: open SSH connection + hardware API session.
    Open Board SSH Connection
    Create Hardware Service Session

Windflex Suite Teardown
    [Documentation]    Standard suite teardown: close all connections.
    Close Board SSH Connection
    Delete All Sessions
