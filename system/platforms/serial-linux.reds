Red/System [
    Title:   "REDSerial Linux Platform Driver"
    Author:  "ANLACO"
    File:    %serial-linux.reds
    Rights:  "Copyright (C) 2026 ANLACO. All rights reserved."
    License: "BSD-3-Clause"
    Purpose: {
        Linux/POSIX implementation for REDSerial library.
        Uses termios API for serial port communication.
    }
]

;-- ============================================================================
;-- Linux/POSIX Constants
;-- ============================================================================

;-- File open flags
#define O_RDONLY        0
#define O_WRONLY        1
#define O_RDWR          2
#define O_NOCTTY        256         ;-- 0400 octal - don't make controlling tty
#define O_NONBLOCK      2048        ;-- 04000 octal - non-blocking mode
#define O_SYNC          1052672     ;-- 04010000 octal - synchronous writes

;-- Termios action flags
#define TCSANOW         0           ;-- apply changes immediately
#define TCSADRAIN       1           ;-- apply after output drain
#define TCSAFLUSH       2           ;-- apply after flush

;-- Input flags (c_iflag)
#define IGNBRK          1           ;-- ignore break condition
#define BRKINT          2           ;-- signal on break
#define IGNPAR          4           ;-- ignore parity errors
#define PARMRK          8           ;-- mark parity errors
#define INPCK           16          ;-- enable input parity check
#define ISTRIP          32          ;-- strip 8th bit
#define INLCR           64          ;-- translate NL to CR
#define IGNCR           128         ;-- ignore CR
#define ICRNL           256         ;-- translate CR to NL
#define IXON            1024        ;-- enable XON/XOFF output control
#define IXOFF           4096        ;-- enable XON/XOFF input control
#define IXANY           2048        ;-- any char restarts output

;-- Output flags (c_oflag)
#define OPOST           1           ;-- post-process output

;-- Control flags (c_cflag)
#define CSIZE           48          ;-- character size mask (060 octal)
#define CS5             0           ;-- 5 bits
#define CS6             16          ;-- 6 bits (020 octal)
#define CS7             32          ;-- 7 bits (040 octal)
#define CS8             48          ;-- 8 bits (060 octal)
#define CSTOPB          64          ;-- 2 stop bits (0100 octal)
#define CREAD           128         ;-- enable receiver (0200 octal)
#define PARENB          256         ;-- enable parity (0400 octal)
#define PARODD          512         ;-- odd parity (01000 octal)
#define HUPCL           1024        ;-- hang up on close (02000 octal)
#define CLOCAL          2048        ;-- ignore modem control (04000 octal)
#define CRTSCTS         80000000h   ;-- hardware flow control

;-- Local flags (c_lflag)
#define ISIG            1           ;-- enable signals
#define ICANON          2           ;-- canonical mode
#define ECHO            8           ;-- echo input
#define ECHOE           16          ;-- echo erase
#define ECHOK           32          ;-- echo kill
#define ECHONL          64          ;-- echo NL
#define IEXTEN          32768       ;-- extended input processing

;-- Special character indices (c_cc array)
#define VMIN            6           ;-- minimum chars to read
#define VTIME           5           ;-- timeout in deciseconds

;-- ============================================================================
;-- Baudrate Constants (Linux specific)
;-- ============================================================================

#define B0              0
#define B50             1
#define B75             2
#define B110            3
#define B134            4
#define B150            5
#define B200            6
#define B300            7
#define B600            8
#define B1200           9
#define B1800           10
#define B2400           11
#define B4800           12
#define B9600           13
#define B19200          14
#define B38400          15
#define B57600          4097
#define B115200         4098
#define B230400         4099
#define B460800         4100
#define B500000         4101
#define B576000         4102
#define B921600         4103
#define B1000000        4104
#define B1152000        4105
#define B1500000        4106
#define B2000000        4107
#define B2500000        4108
#define B3000000        4109
#define B3500000        4110
#define B4000000        4111

;-- ============================================================================
;-- ioctl Request Codes
;-- ============================================================================

#define TCGETS          5401h       ;-- get termios
#define TCSETS          5402h       ;-- set termios
#define TCSETSW         5403h       ;-- set termios, wait for drain
#define TCSETSF         5404h       ;-- set termios, flush first
#define TIOCMGET        5415h       ;-- get modem bits
#define TIOCMSET        5418h       ;-- set modem bits
#define TIOCMBIS        5416h       ;-- set indicated modem bits
#define TIOCMBIC        5417h       ;-- clear indicated modem bits
#define FIONREAD        541Bh       ;-- bytes available to read
#define TCFLSH          540Bh       ;-- flush buffers
#define TIOCEXCL        540Ch       ;-- exclusive access
#define TIOCNXCL        540Dh       ;-- release exclusive access
#define TIOCSBRK        5427h       ;-- set break
#define TIOCCBRK        5428h       ;-- clear break

;-- ============================================================================
;-- Modem Control Lines
;-- ============================================================================

#define TIOCM_LE        1           ;-- Line Enable
#define TIOCM_DTR       2           ;-- Data Terminal Ready
#define TIOCM_RTS       4           ;-- Request To Send
#define TIOCM_ST        8           ;-- Secondary Transmit
#define TIOCM_SR        16          ;-- Secondary Receive
#define TIOCM_CTS       32          ;-- Clear To Send
#define TIOCM_CD        64          ;-- Carrier Detect
#define TIOCM_CAR       64          ;-- Carrier Detect (alias)
#define TIOCM_RI        128         ;-- Ring Indicator
#define TIOCM_RNG       128         ;-- Ring Indicator (alias)
#define TIOCM_DSR       256         ;-- Data Set Ready

;-- ============================================================================
;-- Flush Constants
;-- ============================================================================

#define TCIFLUSH        0           ;-- flush input
#define TCOFLUSH        1           ;-- flush output
#define TCIOFLUSH       2           ;-- flush both

;-- ============================================================================
;-- Termios Structure (Linux x86_64)
;-- ============================================================================

#define NCCS            32          ;-- number of control characters

termios!: alias struct! [
    c_iflag         [integer!]      ;-- input mode flags
    c_oflag         [integer!]      ;-- output mode flags
    c_cflag         [integer!]      ;-- control mode flags
    c_lflag         [integer!]      ;-- local mode flags
    c_line          [byte!]         ;-- line discipline
    c_cc1           [integer!]      ;-- control characters (bytes 0-3)
    c_cc2           [integer!]      ;-- control characters (bytes 4-7)
    c_cc3           [integer!]      ;-- control characters (bytes 8-11)
    c_cc4           [integer!]      ;-- control characters (bytes 12-15)
    c_cc5           [integer!]      ;-- control characters (bytes 16-19)
    c_cc6           [integer!]      ;-- control characters (bytes 20-23)
    c_cc7           [integer!]      ;-- control characters (bytes 24-27)
    c_cc8           [integer!]      ;-- control characters (bytes 28-31)
    c_ispeed        [integer!]      ;-- input speed
    c_ospeed        [integer!]      ;-- output speed
]

;-- ============================================================================
;-- LIBC Imports
;-- ============================================================================

#import [
    LIBC-file cdecl [
        _open: "open" [
            path            [c-string!]
            flags           [integer!]
            return:         [integer!]
        ]
        _close: "close" [
            fd              [integer!]
            return:         [integer!]
        ]
        _read: "read" [
            fd              [integer!]
            buf             [byte-ptr!]
            count           [integer!]
            return:         [integer!]
        ]
        _write: "write" [
            fd              [integer!]
            buf             [byte-ptr!]
            count           [integer!]
            return:         [integer!]
        ]
        _ioctl: "ioctl" [
            [variadic]
            return:         [integer!]
        ]
        tcgetattr: "tcgetattr" [
            fd              [integer!]
            termios         [termios!]
            return:         [integer!]
        ]
        tcsetattr: "tcsetattr" [
            fd              [integer!]
            action          [integer!]
            termios         [termios!]
            return:         [integer!]
        ]
        tcflush: "tcflush" [
            fd              [integer!]
            queue           [integer!]
            return:         [integer!]
        ]
        cfsetispeed: "cfsetispeed" [
            termios         [termios!]
            speed           [integer!]
            return:         [integer!]
        ]
        cfsetospeed: "cfsetospeed" [
            termios         [termios!]
            speed           [integer!]
            return:         [integer!]
        ]
        tcdrain: "tcdrain" [
            fd              [integer!]
            return:         [integer!]
        ]
        strerror: "strerror" [
            errnum          [integer!]
            return:         [c-string!]
        ]
    ]
]

;-- errno access
#import [
    LIBC-file cdecl [
        __errno_location: "__errno_location" [
            return:         [int-ptr!]
        ]
    ]
]

;-- ============================================================================
;-- Platform Context - All Linux-specific implementations
;-- ============================================================================

platform: context [

    ;-- ========================================================================
    ;-- Helper Functions
    ;-- ========================================================================
    
    ;-- Get errno value
    get-errno: func [
        return:     [integer!]
        /local p
    ][
        p: __errno_location
        p/value
    ]
    
    ;-- Convert baudrate to Linux termios constant
    baudrate-to-speed: func [
        baud        [integer!]
        return:     [integer!]
    ][
        switch baud [
            50       [B50]
            75       [B75]
            110      [B110]
            134      [B134]
            150      [B150]
            200      [B200]
            300      [B300]
            600      [B600]
            1200     [B1200]
            1800     [B1800]
            2400     [B2400]
            4800     [B4800]
            9600     [B9600]
            19200    [B19200]
            38400    [B38400]
            57600    [B57600]
            115200   [B115200]
            230400   [B230400]
            460800   [B460800]
            500000   [B500000]
            576000   [B576000]
            921600   [B921600]
            1000000  [B1000000]
            1152000  [B1152000]
            1500000  [B1500000]
            2000000  [B2000000]
            2500000  [B2500000]
            3000000  [B3000000]
            3500000  [B3500000]
            4000000  [B4000000]
            default  [B9600]
        ]
    ]
    
    ;-- Convert databits to Linux termios constant
    databits-to-cflag: func [
        bits        [integer!]
        return:     [integer!]
    ][
        switch bits [
            5       [CS5]
            6       [CS6]
            7       [CS7]
            8       [CS8]
            default [CS8]
        ]
    ]
    
    ;-- ========================================================================
    ;-- Core Platform Functions
    ;-- ========================================================================
    
    ;-- Open serial port
    open: func [
        port        [serial-port!]
        device      [c-string!]
        return:     [integer!]
        /local
            fd      [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if port/is-open [return SERIAL_ERROR_BUSY]
        
        ;-- Open with O_RDWR | O_NOCTTY (blocking mode for proper timeout)
        ;-- O_NOCTTY: don't become controlling terminal
        fd: _open device (O_RDWR or O_NOCTTY)
        
        if fd < 0 [
            port/last-error: SERIAL_ERROR_OPEN
            return SERIAL_ERROR_OPEN
        ]
        
        ;-- Request exclusive access (optional, ignore if fails)
        _ioctl [fd TIOCEXCL]
        
        port/handle: fd
        port/is-open: true
        port/last-error: SERIAL_OK
        port/bytes-rx: 0
        port/bytes-tx: 0
        
        SERIAL_OK
    ]
    
    ;-- Close serial port
    close: func [
        port        [serial-port!]
        return:     [integer!]
        /local
            result  [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if not port/is-open [return SERIAL_OK]
        
        ;-- Release exclusive access
        _ioctl [port/handle TIOCNXCL]
        
        ;-- Drain output before closing
        tcdrain port/handle
        
        result: _close port/handle
        if result < 0 [
            port/last-error: SERIAL_ERROR_CLOSE
            return SERIAL_ERROR_CLOSE
        ]
        
        port/handle: -1
        port/is-open: false
        port/last-error: SERIAL_OK
        
        SERIAL_OK
    ]
    
    ;-- Configure serial port
    configure: func [
        port        [serial-port!]
        baud        [integer!]
        bits        [integer!]
        par         [integer!]
        stop        [integer!]
        flow        [integer!]
        return:     [integer!]
        /local
            tio     [termios!]
            speed   [integer!]
            result  [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if not port/is-open [return SERIAL_ERROR_INVALID]
        
        tio: as termios! allocate size? termios!
        if tio = null [return SERIAL_ERROR_INVALID]
        
        ;-- Get current settings
        result: tcgetattr port/handle tio
        if result < 0 [
            free as byte-ptr! tio
            port/last-error: SERIAL_ERROR_CONFIG
            return SERIAL_ERROR_CONFIG
        ]
        
        ;-- Configure raw mode (disable all processing)
        tio/c_iflag: IGNPAR                          ;-- ignore parity errors
        tio/c_oflag: 0                               ;-- raw output
        tio/c_lflag: 0                               ;-- raw input, no echo
        
        ;-- Control flags: enable receiver, ignore modem control
        tio/c_cflag: CREAD or CLOCAL
        tio/c_cflag: tio/c_cflag or databits-to-cflag bits
        
        ;-- Parity configuration
        switch par [
            PARITY_ODD [
                tio/c_cflag: tio/c_cflag or PARENB or PARODD
                tio/c_iflag: tio/c_iflag or INPCK
            ]
            PARITY_EVEN [
                tio/c_cflag: tio/c_cflag or PARENB
                tio/c_iflag: tio/c_iflag or INPCK
            ]
            PARITY_MARK [
                tio/c_cflag: tio/c_cflag or PARENB or PARODD
                ;-- Mark parity: set PARMRK for marking
                tio/c_iflag: tio/c_iflag or INPCK or PARMRK
            ]
            PARITY_SPACE [
                tio/c_cflag: tio/c_cflag or PARENB
                ;-- Space parity: clear PARODD
                tio/c_iflag: tio/c_iflag or INPCK
            ]
            default []  ;-- PARITY_NONE - no flags needed
        ]
        
        ;-- Stop bits
        if stop = STOPBITS_2 [
            tio/c_cflag: tio/c_cflag or CSTOPB
        ]
        ;-- Note: STOPBITS_1_5 not supported on Linux, fallback to 1
        
        ;-- Flow control
        switch flow [
            FLOW_RTSCTS [
                tio/c_cflag: tio/c_cflag or CRTSCTS
            ]
            FLOW_XONXOFF [
                tio/c_iflag: tio/c_iflag or IXON or IXOFF
            ]
            FLOW_DSRDTR [
                ;-- DSR/DTR not directly supported, use RTS/CTS as fallback
                tio/c_cflag: tio/c_cflag or CRTSCTS
            ]
            default []  ;-- FLOW_NONE
        ]
        
        ;-- Set VMIN and VTIME for read behavior
        ;-- VMIN=0, VTIME=timeout/100 -> return after timeout or data
        ;-- Store in c_cc2 (bytes 4-7, VTIME at index 5, VMIN at index 6)
        tio/c_cc2: (port/timeout-read / 100) << 8   ;-- VTIME
        tio/c_cc2: tio/c_cc2 and FFFFFF00h          ;-- VMIN = 0
        
        ;-- Set baudrate
        speed: baudrate-to-speed baud
        cfsetispeed tio speed
        cfsetospeed tio speed
        
        ;-- Flush and apply settings
        tcflush port/handle TCIOFLUSH
        result: tcsetattr port/handle TCSANOW tio
        
        free as byte-ptr! tio
        
        if result < 0 [
            port/last-error: SERIAL_ERROR_CONFIG
            return SERIAL_ERROR_CONFIG
        ]
        
        ;-- Store configuration in port structure
        port/baudrate: baud
        port/databits: bits
        port/parity: par
        port/stopbits: stop
        port/flowcontrol: flow
        port/last-error: SERIAL_OK
        
        SERIAL_OK
    ]
    
    ;-- Read data from serial port
    read: func [
        port        [serial-port!]
        buffer      [byte-ptr!]
        size        [integer!]
        return:     [integer!]          ;-- bytes read or negative error
        /local
            bytes-read  [integer!]
            err         [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if not port/is-open [return SERIAL_ERROR_INVALID]
        if buffer = null [return SERIAL_ERROR_INVALID]
        if size <= 0 [return 0]
        
        bytes-read: _read port/handle buffer size
        
        if bytes-read < 0 [
            err: get-errno
            if any [err = 11 err = 35] [    ;-- EAGAIN or EWOULDBLOCK
                return 0                     ;-- no data available
            ]
            port/last-error: SERIAL_ERROR_READ
            return SERIAL_ERROR_READ
        ]
        
        port/bytes-rx: port/bytes-rx + bytes-read
        port/last-error: SERIAL_OK
        bytes-read
    ]
    
    ;-- Write data to serial port
    write: func [
        port            [serial-port!]
        buffer          [byte-ptr!]
        size            [integer!]
        return:         [integer!]      ;-- bytes written or negative error
        /local
            bytes-written   [integer!]
            err             [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if not port/is-open [return SERIAL_ERROR_INVALID]
        if buffer = null [return SERIAL_ERROR_INVALID]
        if size <= 0 [return 0]
        
        bytes-written: _write port/handle buffer size
        
        if bytes-written < 0 [
            err: get-errno
            if any [err = 11 err = 35] [    ;-- EAGAIN or EWOULDBLOCK
                return 0                     ;-- buffer full
            ]
            port/last-error: SERIAL_ERROR_WRITE
            return SERIAL_ERROR_WRITE
        ]
        
        port/bytes-tx: port/bytes-tx + bytes-written
        port/last-error: SERIAL_OK
        bytes-written
    ]
    
    ;-- Get bytes available for reading
    available: func [
        port        [serial-port!]
        return:     [integer!]
        /local
            count   [integer!]
            result  [integer!]
    ][
        if port = null [return 0]
        if not port/is-open [return 0]
        
        count: 0
        result: _ioctl [port/handle FIONREAD :count]
        either result < 0 [0][count]
    ]
    
    ;-- Flush buffers
    flush: func [
        port        [serial-port!]
        input?      [logic!]
        output?     [logic!]
        return:     [integer!]
        /local
            queue   [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if not port/is-open [return SERIAL_ERROR_INVALID]
        
        either all [input? output?] [
            queue: TCIOFLUSH
        ][
            either input? [queue: TCIFLUSH][queue: TCOFLUSH]
        ]
        
        tcflush port/handle queue
        SERIAL_OK
    ]
    
    ;-- Drain output (wait for all data to be transmitted)
    drain: func [
        port        [serial-port!]
        return:     [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if not port/is-open [return SERIAL_ERROR_INVALID]
        
        tcdrain port/handle
        SERIAL_OK
    ]
    
    ;-- Set DTR line
    set-dtr: func [
        port        [serial-port!]
        state       [logic!]
        return:     [integer!]
        /local
            flags   [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if not port/is-open [return SERIAL_ERROR_INVALID]
        
        flags: TIOCM_DTR
        either state [
            _ioctl [port/handle TIOCMBIS :flags]
        ][
            _ioctl [port/handle TIOCMBIC :flags]
        ]
        
        SERIAL_OK
    ]
    
    ;-- Set RTS line
    set-rts: func [
        port        [serial-port!]
        state       [logic!]
        return:     [integer!]
        /local
            flags   [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if not port/is-open [return SERIAL_ERROR_INVALID]
        
        flags: TIOCM_RTS
        either state [
            _ioctl [port/handle TIOCMBIS :flags]
        ][
            _ioctl [port/handle TIOCMBIC :flags]
        ]
        
        SERIAL_OK
    ]
    
    ;-- Send break signal
    send-break: func [
        port        [serial-port!]
        duration    [integer!]          ;-- duration in ms (0 = default ~250ms)
        return:     [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if not port/is-open [return SERIAL_ERROR_INVALID]
        
        _ioctl [port/handle TIOCSBRK]
        ;-- TODO: sleep for duration
        _ioctl [port/handle TIOCCBRK]
        
        SERIAL_OK
    ]
    
    ;-- Get modem status bits
    get-modem-bits: func [
        port        [serial-port!]
        return:     [integer!]          ;-- bitmask or negative error
        /local
            flags   [integer!]
            result  [integer!]
    ][
        if port = null [return SERIAL_ERROR_INVALID]
        if not port/is-open [return SERIAL_ERROR_INVALID]
        
        flags: 0
        result: _ioctl [port/handle TIOCMGET :flags]
        either result < 0 [SERIAL_ERROR_READ][flags]
    ]
    
    ;-- Get CTS state
    get-cts: func [
        port        [serial-port!]
        return:     [logic!]
        /local
            flags   [integer!]
    ][
        flags: get-modem-bits port
        if flags < 0 [return false]
        (flags and TIOCM_CTS) <> 0
    ]
    
    ;-- Get DSR state
    get-dsr: func [
        port        [serial-port!]
        return:     [logic!]
        /local
            flags   [integer!]
    ][
        flags: get-modem-bits port
        if flags < 0 [return false]
        (flags and TIOCM_DSR) <> 0
    ]
    
    ;-- Get CD (Carrier Detect) state
    get-cd: func [
        port        [serial-port!]
        return:     [logic!]
        /local
            flags   [integer!]
    ][
        flags: get-modem-bits port
        if flags < 0 [return false]
        (flags and TIOCM_CD) <> 0
    ]
    
    ;-- Get RI (Ring Indicator) state
    get-ri: func [
        port        [serial-port!]
        return:     [logic!]
        /local
            flags   [integer!]
    ][
        flags: get-modem-bits port
        if flags < 0 [return false]
        (flags and TIOCM_RI) <> 0
    ]

]   ;-- end platform context
