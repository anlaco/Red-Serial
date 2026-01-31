Red [
    Title:   "REDSerial High-Level Example"
    Author:  "ANLACO"
    File:    %example-red.red
    Purpose: {
        Example using REDSerial high-level Red API.
        Reads ADC data from ESP32.
    }
]

;-- Include the serial library
#include %../Red-Serial.red

print "REDSerial High-Level API Example"
print "================================="
print ""

;-- Open serial port with configuration (5 second timeout)
port: open-serial/config/timeout "/dev/ttyUSB0" 115200 8 0 1 0 5000

either port [
    print ["Port opened: " port/device]
    print ["Baudrate: " port/baudrate]
    print ""
    
    ;-- Flush any old data
    flush-serial/input port
    
    ;-- Read 10 lines
    print "Reading 10 lines from ESP32:"
    print ""
    
    repeat i 10 [
        line: read-line-serial port
        if line [
            print [pad/left i 2 ": " line]
        ]
    ]
    
    print ""
    print "Done!"
    
    ;-- Close port
    close-serial port
][
    print "ERROR: Could not open serial port!"
    print "Make sure:"
    print "  1. ESP32 is connected"
    print "  2. You have permissions (run with sudo or add user to dialout group)"
]
