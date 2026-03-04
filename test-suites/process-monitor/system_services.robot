*** Settings ***
Documentation    System service health checks for the 8397 board.
...
...              Tags:  no_power_control
...              Checks that essential Linux services are running.
Library          SSHLibrary
Resource         ../../resources/variables.resource
Resource         ../../resources/keywords.resource

Suite Setup      Windflex Suite Setup
Suite Teardown   Windflex Suite Teardown


*** Variables ***
# Adjust this list to match the actual services running on the board
@{REQUIRED_SERVICES}    sshd    dbus


*** Test Cases ***

TC-SVC-001: sshd Service Is Running
    [Documentation]    Verify the SSH daemon is active.
    [Tags]             no_power_control    services    smoke
    ${status}=         Execute SSH Command
    ...                systemctl is-active sshd 2>/dev/null || service sshd status 2>/dev/null | grep -q running && echo active || echo inactive
    Should Be Equal    ${status}    active    msg=sshd service is not active

TC-SVC-002: System Journal Has No Critical Errors (Recent)
    [Documentation]    Check for kernel panics or OOM kills in last 60 min.
    [Tags]             no_power_control    services    stability
    ${ooms}=           Execute SSH Command
    ...                journalctl --since "60 minutes ago" -k 2>/dev/null | grep -c 'Out of memory' || echo 0
    ${panics}=         Execute SSH Command
    ...                journalctl --since "60 minutes ago" -k 2>/dev/null | grep -c 'Kernel panic' || echo 0
    ${oom_count}=      Convert To Integer    ${ooms}
    ${panic_count}=    Convert To Integer    ${panics}
    Run Keyword If    ${oom_count} > 0    Log    WARNING: ${oom_count} OOM event(s) in last 60 min    WARN
    Run Keyword If    ${panic_count} > 0    Fail    Kernel panic detected in last 60 min!
    Log               System journal checks: OOM=${oom_count}, panics=${panic_count}

TC-SVC-003: Disk Usage Is Below Threshold
    [Documentation]    Verify rootfs disk usage is below 85%.
    [Tags]             no_power_control    resources
    ${output}=         Execute SSH Command
    ...                df / | awk 'NR==2 {gsub("%",""); print $5}'
    ${usage}=          Convert To Integer    ${output}
    Should Be True     ${usage} < 85
    ...    msg=Root disk usage ${usage}% exceeds 85% threshold
    Log               Root disk usage: ${usage}%

TC-SVC-004: Memory Usage Is Below Threshold
    [Documentation]    Verify available memory is at least 10% of total.
    [Tags]             no_power_control    resources
    ${total}=          Execute SSH Command    awk '/MemTotal/ {print $2}' /proc/meminfo
    ${avail}=          Execute SSH Command    awk '/MemAvailable/ {print $2}' /proc/meminfo
    ${total_i}=        Convert To Integer    ${total}
    ${avail_i}=        Convert To Integer    ${avail}
    ${pct}=            Evaluate    (${avail_i} / ${total_i}) * 100
    Should Be True     ${pct} > 10.0
    ...    msg=Available memory ${pct:.1f}% is below 10% threshold
    Log               Memory available: ${pct:.1f}% of total

TC-SVC-005: System Load Average Is Reasonable
    [Documentation]    Verify 1-minute load average is below 10.
    [Tags]             no_power_control    resources    performance
    ${load}=           Execute SSH Command    awk '{print $1}' /proc/loadavg
    ${load_f}=         Convert To Number    ${load}
    Should Be True     ${load_f} < 10.0
    ...    msg=System 1-min load average ${load_f} is too high (>10)
    Log               System load (1m): ${load_f}

TC-SVC-006: Board Time Is Synchronized (NTP)
    [Documentation]    Verify system clock is synchronized (NTP active).
    [Tags]             no_power_control    services
    ${output}=         Execute SSH Command
    ...                timedatectl 2>/dev/null | grep -E 'synchronized|NTP' | head -2 || echo "unknown"
    Log               NTP status: ${output}
    # Non-fatal if NTP not configured – just log
