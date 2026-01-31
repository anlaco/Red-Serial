Red/System [
    Title:   "REDSerial API - Public Interface"
    Author:  "ANLACO"
    File:    %serial-api.reds
    Rights:  "Copyright (C) 2026 ANLACO. All rights reserved."
    License: "BSD-3-Clause"
    Purpose: {
        Public API for REDSerial library (Red/System level).
        Provides platform-independent functions that delegate to
        platform-specific implementations.
    }
]

;-- Include core definitions
#include %serial-core.reds

;-- Include platform-specific implementation
;-- In the future: #switch OS [Windows [...] #default [...]]
#include %platforms/serial-linux.reds

;-- ============================================================================
;-- Public API Functions
;-- ============================================================================

;-- Create a new serial port instance
serial-new: func [
    return:         [serial-port!]
    /local
        port        [serial-port!]
][
    port: as serial-port! allocate size? serial-port!
    if port = null [return null]
    
    port/handle:        -1
    port/is-open:       false
    port/baudrate:      9600
    port/databits:      8
    port/parity:        PARITY_NONE
    port/stopbits:      STOPBITS_1
    port/flowcontrol:   FLOW_NONE
    port/timeout-read:  SERIAL_DEFAULT_TIMEOUT
    port/timeout-write: SERIAL_DEFAULT_TIMEOUT
    port/last-error:    SERIAL_OK
    port/bytes-rx:      0
    port/bytes-tx:      0
    
    port
]

;-- Free serial port instance
serial-free: func [
    port        [serial-port!]
][
    if port <> null [
        if port/is-open [serial-close port]
        free as byte-ptr! port
    ]
]

;-- Open a serial port
serial-open: func [
    port        [serial-port!]
    device      [c-string!]         ;-- e.g., "/dev/ttyUSB0"
    return:     [integer!]
][
    ;-- Just open, don't configure automatically
    ;-- Configuration should be done explicitly by caller
    platform/open port device
]

;-- Close a serial port
serial-close: func [
    port        [serial-port!]
    return:     [integer!]
][
    platform/close port
]

;-- Check if port is open
serial-is-open?: func [
    port        [serial-port!]
    return:     [logic!]
][
    if port = null [return false]
    port/is-open
]

;-- Configure serial port (full configuration)
serial-configure: func [
    port        [serial-port!]
    baud        [integer!]
    bits        [integer!]
    par         [integer!]
    stop        [integer!]
    flow        [integer!]
    return:     [integer!]
][
    platform/configure port baud bits par stop flow
]

;-- Set baudrate only
serial-set-baudrate: func [
    port        [serial-port!]
    baud        [integer!]
    return:     [integer!]
][
    platform/configure port baud port/databits port/parity port/stopbits port/flowcontrol
]

;-- Set timeout values (in milliseconds)
serial-set-timeout: func [
    port            [serial-port!]
    read-timeout    [integer!]
    write-timeout   [integer!]
    return:         [integer!]
][
    if port = null [return SERIAL_ERROR_INVALID]
    
    port/timeout-read: read-timeout
    port/timeout-write: write-timeout
    
    ;-- Re-apply configuration if port is open
    if port/is-open [
        return platform/configure port 
            port/baudrate 
            port/databits 
            port/parity 
            port/stopbits 
            port/flowcontrol
    ]
    SERIAL_OK
]

;-- ============================================================================
;-- Data Transfer Functions
;-- ============================================================================

;-- Read data from serial port
serial-read: func [
    port        [serial-port!]
    buffer      [byte-ptr!]
    size        [integer!]
    return:     [integer!]          ;-- bytes read or negative error code
][
    platform/read port buffer size
]

;-- Write data to serial port
serial-write: func [
    port        [serial-port!]
    buffer      [byte-ptr!]
    size        [integer!]
    return:     [integer!]          ;-- bytes written or negative error code
][
    platform/write port buffer size
]

;-- Write a c-string to serial port
serial-write-string: func [
    port        [serial-port!]
    str         [c-string!]
    return:     [integer!]
    /local
        len     [integer!]
][
    len: length? str
    platform/write port as byte-ptr! str len
]

;-- Read a single byte
serial-read-byte: func [
    port        [serial-port!]
    return:     [integer!]          ;-- byte value (0-255) or negative error
    /local
        buf     [byte!]
        result  [integer!]
][
    buf: #"^(00)"
    result: platform/read port :buf 1
    if result < 0 [return result]
    if result = 0 [return SERIAL_ERROR_TIMEOUT]
    as integer! buf
]

;-- Write a single byte
serial-write-byte: func [
    port        [serial-port!]
    b           [byte!]
    return:     [integer!]
][
    platform/write port :b 1
]

;-- Get number of bytes available for reading
serial-available: func [
    port        [serial-port!]
    return:     [integer!]
][
    platform/available port
]

;-- ============================================================================
;-- Buffer Control Functions
;-- ============================================================================

;-- Flush input and/or output buffers
serial-flush: func [
    port        [serial-port!]
    input?      [logic!]
    output?     [logic!]
    return:     [integer!]
][
    platform/flush port input? output?
]

;-- Flush input buffer
serial-flush-input: func [
    port        [serial-port!]
    return:     [integer!]
][
    platform/flush port true false
]

;-- Flush output buffer
serial-flush-output: func [
    port        [serial-port!]
    return:     [integer!]
][
    platform/flush port false true
]

;-- Drain output (wait for transmission to complete)
serial-drain: func [
    port        [serial-port!]
    return:     [integer!]
][
    platform/drain port
]

;-- ============================================================================
;-- Modem Control Functions
;-- ============================================================================

;-- Set DTR line state
serial-set-dtr: func [
    port        [serial-port!]
    state       [logic!]
    return:     [integer!]
][
    platform/set-dtr port state
]

;-- Set RTS line state
serial-set-rts: func [
    port        [serial-port!]
    state       [logic!]
    return:     [integer!]
][
    platform/set-rts port state
]

;-- Get CTS line state
serial-get-cts: func [
    port        [serial-port!]
    return:     [logic!]
][
    platform/get-cts port
]

;-- Get DSR line state
serial-get-dsr: func [
    port        [serial-port!]
    return:     [logic!]
][
    platform/get-dsr port
]

;-- Get Carrier Detect state
serial-get-cd: func [
    port        [serial-port!]
    return:     [logic!]
][
    platform/get-cd port
]

;-- Get Ring Indicator state
serial-get-ri: func [
    port        [serial-port!]
    return:     [logic!]
][
    platform/get-ri port
]

;-- Send break signal
serial-send-break: func [
    port        [serial-port!]
    duration    [integer!]          ;-- duration in ms (0 = default)
    return:     [integer!]
][
    platform/send-break port duration
]

;-- ============================================================================
;-- Error Handling Functions
;-- ============================================================================

;-- Get last error code
serial-last-error: func [
    port        [serial-port!]
    return:     [integer!]
][
    if port = null [return SERIAL_ERROR_INVALID]
    port/last-error
]

;-- Get error description string
serial-error-string: func [
    error       [integer!]
    return:     [c-string!]
][
    switch error [
        SERIAL_OK               ["No error"]
        SERIAL_ERROR_OPEN       ["Failed to open port"]
        SERIAL_ERROR_CLOSE      ["Failed to close port"]
        SERIAL_ERROR_CONFIG     ["Failed to configure port"]
        SERIAL_ERROR_READ       ["Read error"]
        SERIAL_ERROR_WRITE      ["Write error"]
        SERIAL_ERROR_TIMEOUT    ["Timeout"]
        SERIAL_ERROR_INVALID    ["Invalid parameter"]
        SERIAL_ERROR_BUSY       ["Port is busy"]
        SERIAL_ERROR_NOPORT     ["Port not found"]
        SERIAL_ERROR_PERM       ["Permission denied"]
        SERIAL_ERROR_BREAK      ["Break condition"]
        SERIAL_ERROR_FRAME      ["Framing error"]
        SERIAL_ERROR_PARITY     ["Parity error"]
        SERIAL_ERROR_OVERRUN    ["Buffer overrun"]
        default                 ["Unknown error"]
    ]
]

;-- ============================================================================
;-- Diagnostic Functions
;-- ============================================================================

;-- Print port configuration (for debugging)
serial-print-info: func [
    port        [serial-port!]
][
    if port = null [
        print ["Serial port: NULL" lf]
        exit
    ]
    
    print ["Serial port info:" lf]
    print ["  Handle:       " port/handle lf]
    print ["  Open:         " either port/is-open ["yes"]["no"] lf]
    print ["  Baudrate:     " port/baudrate lf]
    print ["  Data bits:    " port/databits lf]
    print ["  Parity:       " port/parity lf]
    print ["  Stop bits:    " port/stopbits lf]
    print ["  Flow control: " port/flowcontrol lf]
    print ["  Read timeout: " port/timeout-read " ms" lf]
    print ["  Write timeout:" port/timeout-write " ms" lf]
    print ["  Bytes RX:     " port/bytes-rx lf]
    print ["  Bytes TX:     " port/bytes-tx lf]
    print ["  Last error:   " port/last-error lf]
]

;-- Get total bytes received
serial-bytes-received: func [
    port        [serial-port!]
    return:     [integer!]
][
    if port = null [return 0]
    port/bytes-rx
]

;-- Get total bytes transmitted
serial-bytes-transmitted: func [
    port        [serial-port!]
    return:     [integer!]
][
    if port = null [return 0]
    port/bytes-tx
]

;-- Reset statistics
serial-reset-stats: func [
    port        [serial-port!]
][
    if port <> null [
        port/bytes-rx: 0
        port/bytes-tx: 0
    ]
]
