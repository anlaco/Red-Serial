Red/System [
    Title:   "REDSerial Core - Common Definitions"
    Author:  "ANLACO"
    File:    %serial-core.reds
    Rights:  "Copyright (C) 2026 ANLACO. All rights reserved."
    License: "BSD-3-Clause"
    Purpose: {
        Core definitions for REDSerial library.
        Contains platform-independent structures, enumerations and constants.
    }
]

;-- ============================================================================
;-- Constants
;-- ============================================================================

#define SERIAL_MAX_PORTS        256
#define SERIAL_DEFAULT_TIMEOUT  1000    ;-- milliseconds
#define SERIAL_MAX_DEVICE_NAME  256     ;-- max length for device path

;-- ============================================================================
;-- Baudrate Enumeration
;-- ============================================================================

#enum baudrate! [
    BAUD_50:        50
    BAUD_75:        75
    BAUD_110:       110
    BAUD_134:       134
    BAUD_150:       150
    BAUD_200:       200
    BAUD_300:       300
    BAUD_600:       600
    BAUD_1200:      1200
    BAUD_1800:      1800
    BAUD_2400:      2400
    BAUD_4800:      4800
    BAUD_9600:      9600
    BAUD_19200:     19200
    BAUD_38400:     38400
    BAUD_57600:     57600
    BAUD_115200:    115200
    BAUD_230400:    230400
    BAUD_460800:    460800
    BAUD_500000:    500000
    BAUD_576000:    576000
    BAUD_921600:    921600
    BAUD_1000000:   1000000
    BAUD_1152000:   1152000
    BAUD_1500000:   1500000
    BAUD_2000000:   2000000
    BAUD_2500000:   2500000
    BAUD_3000000:   3000000
    BAUD_3500000:   3500000
    BAUD_4000000:   4000000
]

;-- ============================================================================
;-- Data Bits Enumeration
;-- ============================================================================

#enum databits! [
    DATABITS_5: 5
    DATABITS_6: 6
    DATABITS_7: 7
    DATABITS_8: 8
]

;-- ============================================================================
;-- Parity Enumeration
;-- ============================================================================

#enum parity! [
    PARITY_NONE:    0
    PARITY_ODD:     1
    PARITY_EVEN:    2
    PARITY_MARK:    3
    PARITY_SPACE:   4
]

;-- ============================================================================
;-- Stop Bits Enumeration
;-- ============================================================================

#enum stopbits! [
    STOPBITS_1:     1
    STOPBITS_1_5:   15  ;-- 1.5 stop bits (represented as 15 for clarity)
    STOPBITS_2:     2
]

;-- ============================================================================
;-- Flow Control Enumeration
;-- ============================================================================

#enum flowcontrol! [
    FLOW_NONE:      0
    FLOW_XONXOFF:   1   ;-- Software flow control
    FLOW_RTSCTS:    2   ;-- Hardware flow control (RTS/CTS)
    FLOW_DSRDTR:    3   ;-- Hardware flow control (DSR/DTR)
]

;-- ============================================================================
;-- Error Codes Enumeration
;-- ============================================================================

#enum serial-error! [
    SERIAL_OK:              0
    SERIAL_ERROR_OPEN:      -1
    SERIAL_ERROR_CLOSE:     -2
    SERIAL_ERROR_CONFIG:    -3
    SERIAL_ERROR_READ:      -4
    SERIAL_ERROR_WRITE:     -5
    SERIAL_ERROR_TIMEOUT:   -6
    SERIAL_ERROR_INVALID:   -7
    SERIAL_ERROR_BUSY:      -8
    SERIAL_ERROR_NOPORT:    -9
    SERIAL_ERROR_PERM:      -10
    SERIAL_ERROR_BREAK:     -11
    SERIAL_ERROR_FRAME:     -12
    SERIAL_ERROR_PARITY:    -13
    SERIAL_ERROR_OVERRUN:   -14
]

;-- ============================================================================
;-- Serial Port Structure
;-- ============================================================================

serial-port!: alias struct! [
    ;-- Handle/descriptor
    handle          [integer!]          ;-- file descriptor (Linux) or HANDLE (Windows)
    
    ;-- State
    is-open         [logic!]            ;-- port open status
    
    ;-- Configuration
    baudrate        [integer!]          ;-- current baudrate
    databits        [integer!]          ;-- data bits (5-8)
    parity          [integer!]          ;-- parity setting
    stopbits        [integer!]          ;-- stop bits
    flowcontrol     [integer!]          ;-- flow control mode
    
    ;-- Timeouts (milliseconds)
    timeout-read    [integer!]          ;-- read timeout
    timeout-write   [integer!]          ;-- write timeout
    
    ;-- Error tracking
    last-error      [integer!]          ;-- last error code
    
    ;-- Statistics (optional, for debugging)
    bytes-rx        [integer!]          ;-- total bytes received
    bytes-tx        [integer!]          ;-- total bytes transmitted
]

;-- ============================================================================
;-- Helper Macros
;-- ============================================================================

;-- Check if a serial port pointer is valid
#define SERIAL_VALID?(port) [
    all [port <> null port/handle >= 0]
]

;-- Check if port is open
#define SERIAL_OPEN?(port) [
    all [port <> null port/is-open]
]
