*** Settings ***
Documentation    Process stability monitor for the powermanager process on the 8397 board.
...
...              Tags:  no_power_control, process_monitor
...              Monitors that powermanager keeps running with a stable PID.
...              Suitable for non-programmable power supply environments.
Library          SSHLibrary
Library          Collections
Resource         ../../resources/variables.resource
Resource         ../../resources/keywords.resource

Suite Setup      Windflex Suite Setup
Suite Teardown   Windflex Suite Teardown


*** Variables ***
${MONITOR_DURATION_S}    10
${PROCESS_NAME}          powermanager


*** Test Cases ***

TC-PM-001: powermanager Process Is Running
    [Documentation]    Verify that the powermanager process is running on the board.
    [Tags]             no_power_control    process_monitor    smoke
    ${pid}=            Get Process PID    ${PROCESS_NAME}
    Should Not Be Empty    ${pid}
    Log                powermanager PID: ${pid}

TC-PM-002: powermanager Process Is Stable Over 10 Seconds
    [Documentation]    Monitor powermanager for 10 seconds and verify it does not restart.
    ...
    ...    Steps:
    ...      1. Get initial PID
    ...      2. Wait 10 seconds
    ...      3. Get final PID
    ...      4. Verify PIDs match (no restart)
    [Tags]             no_power_control    process_monitor
    # Step 1: initial PID
    ${pid1}=           Get Process PID    ${PROCESS_NAME}
    Log                Initial PID: ${pid1}

    # Step 2: wait
    Sleep              ${MONITOR_DURATION_S}s    Monitoring for ${MONITOR_DURATION_S} seconds...

    # Step 3: final PID
    ${pid2}=           Get Process PID    ${PROCESS_NAME}
    Log                Final PID: ${pid2}

    # Step 4: compare
    Should Be Equal As Strings    ${pid1}    ${pid2}
    ...    msg=powermanager restarted during monitoring (PID: ${pid1} -> ${pid2})    values=False
    Log    powermanager is stable (PID: ${pid1})

TC-PM-003: powermanager CPU Usage Is Reasonable
    [Documentation]    Verify powermanager CPU usage is below 80%.
    [Tags]             no_power_control    process_monitor    performance
    ${pid}=            Get Process PID    ${PROCESS_NAME}
    # Get CPU% via ps (snapshot, not average)
    ${cpu}=            Execute SSH Command
    ...                ps -p ${pid} -o %cpu= 2>/dev/null | tr -d ' ' || echo "0"
    ${cpu_float}=      Convert To Number    ${cpu}
    Should Be True     ${cpu_float} < 80.0
    ...    msg=powermanager CPU usage ${cpu_float}% exceeds 80%
    Log                powermanager CPU usage: ${cpu_float}%

TC-PM-004: powermanager Memory Usage Is Reasonable
    [Documentation]    Verify powermanager RSS memory is below 100 MB.
    [Tags]             no_power_control    process_monitor    performance
    ${pid}=            Get Process PID    ${PROCESS_NAME}
    # RSS in KB
    ${rss_kb}=         Execute SSH Command
    ...                ps -p ${pid} -o rss= 2>/dev/null | tr -d ' ' || echo "0"
    ${rss_int}=        Convert To Integer    ${rss_kb}
    ${rss_mb}=         Evaluate    ${rss_int} / 1024.0
    Should Be True     ${rss_mb} < 100.0
    ...    msg=powermanager RSS ${rss_mb:.1f} MB exceeds 100 MB limit
    Log                powermanager RSS: ${rss_mb:.1f} MB

TC-PM-005: powermanager Log File Exists (If Applicable)
    [Documentation]    Check if powermanager produces a log file (optional, non-fatal).
    [Tags]             no_power_control    process_monitor
    ${output}=         Execute SSH Command
    ...                find /var/log -name '*powermanager*' -o -name '*power_manager*' 2>/dev/null | head -3 || echo "none"
    Log                powermanager log files: ${output}
    # This test always passes – just logs the finding
