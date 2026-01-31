Red/System [
    Title:   "REDSerial Basic Example"
    Author:  "ANLACO"
    File:    %basic.reds
    Purpose: {
        Basic example demonstrating REDSerial library usage.
        Shows how to open, configure, read/write, and close a serial port.
    }
]

;-- Include the serial API
#include %../system/serial-api.reds

;-- ============================================================================
;-- Example: Basic Serial Communication
;-- ============================================================================

;-- Declare variables
port:       as serial-port! 0
result:     0
avail:      0
written:    0
bytes-read: 0
buffer:     as byte-ptr! 0
device:     "/dev/ttyUSB0"    ;-- ESP32

print ["REDSerial Basic Example" lf]
print ["======================" lf lf]

;-- Create a new serial port instance
port: serial-new

if port = null [
    print ["Error: Failed to allocate serial port" lf]
    quit 1
]

print ["Serial port instance created" lf]

;-- Try to open the port
;-- Change this to your actual serial device
device: "/dev/ttyUSB0"

print ["Opening " device "..." lf]

result: serial-open port device

either result = SERIAL_OK [
    print ["Port opened successfully!" lf lf]
    
    ;-- Print port info
    serial-print-info port
    print [lf]
    
    ;-- Configure: 115200 baud, 8N1, no flow control
    print ["Configuring: 115200 8N1..." lf]
    result: serial-configure port 115200 8 PARITY_NONE STOPBITS_1 FLOW_NONE
    
    either result = SERIAL_OK [
        print ["Configuration successful" lf lf]
        
        ;-- Check how many bytes are available
        avail: serial-available port
        print ["Bytes available: " avail lf]
        
        ;-- Write a test string
        print ["Writing 'AT' command..." lf]
        written: serial-write-string port "AT^M^J"
        print ["Bytes written: " written lf]
        
        ;-- Wait a bit and read response
        ;-- In a real application you'd use proper timing
        print ["Reading response..." lf]
        
        buffer: allocate 256
        bytes-read: serial-read port buffer 255
        
        either bytes-read > 0 [
            buffer/bytes-read: #"^(00)"  ;-- null terminate
            print ["Received " bytes-read " bytes: " as c-string! buffer lf]
        ][
            print ["No data received (timeout or empty)" lf]
        ]
        
        free buffer
        
        ;-- Show statistics
        print [lf "Statistics:" lf]
        print ["  Total TX: " serial-bytes-transmitted port " bytes" lf]
        print ["  Total RX: " serial-bytes-received port " bytes" lf]
        
    ][
        print ["Error: Configuration failed - " serial-error-string result lf]
    ]
    
    ;-- Close the port
    print [lf "Closing port..." lf]
    serial-close port
    print ["Port closed" lf]
    
][
    print ["Error: Failed to open port - " serial-error-string result lf]
    print ["Make sure:" lf]
    print ["  1. The device exists" lf]
    print ["  2. You have permission: sudo chmod 666 /dev/ttyUSB0" lf]
    print ["  3. Or add user to dialout: sudo usermod -aG dialout $USER" lf]
]

;-- Free the instance
serial-free port

print [lf "Example complete." lf]
