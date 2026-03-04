*** Settings ***
Documentation    Global variables for all Windflex test suites.
...              Override at runtime with --variable BOARD_IP:<ip>

*** Variables ***
# Board / SSH settings
${BOARD_IP}                 192.168.1.100
${BOARD_SSH_PORT}           22
${BOARD_SSH_USER}           root
${BOARD_SSH_KEY}            /root/.ssh/id_rsa
${BOARD_SSH_TIMEOUT}        30

# Hardware Service
${HARDWARE_SERVICE}         http://hardware-service:8000
${API_TIMEOUT}              30

# Power
${POWER_MODEL}              Non-programmable
${REQUIRED_POWER_TAG}       requires_power_control

# Process monitoring
${MONITOR_INTERVAL_S}       10
${POWERMANAGER_PROCESS}     powermanager

# Test thresholds
${SSH_RETRY_COUNT}          5
${SSH_RETRY_DELAY}          10s
${PROCESS_PID_STABLE_WAIT}  10s
