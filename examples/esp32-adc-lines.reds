Red/System [
    Title:   "REDSerial ESP32 ADC Reader (Line Mode)"
    Author:  "ANLACO"
    File:    %esp32-adc-lines.reds
    Purpose: {
        Read ADC data from ESP32 line by line.
    }
]

#include %../system/serial-api.reds

;-- Variables
port:       as serial-port! 0
result:     0
byte-val:   0
lines:      0
idx:        0
buffer:     as byte-ptr! 0
device:     "/dev/ttyUSB0"

print ["REDSerial - ESP32 ADC Reader (Line Mode)" lf]
print ["=========================================" lf lf]

;-- Create port
port: serial-new
if port = null [
    print ["Error: Failed to allocate" lf]
    quit 1
]

;-- Open
print ["Opening " device "..." lf]
result: serial-open port device

either result = SERIAL_OK [
    print ["Port opened!" lf]
    
    ;-- Configure: 115200 8N1
    result: serial-configure port 115200 8 PARITY_NONE STOPBITS_1 FLOW_NONE
    
    either result = SERIAL_OK [
        print ["Configured: 115200 8N1" lf]
        print ["Reading 10 lines of ADC data..." lf lf]
        
        ;-- Flush old data
        serial-flush-input port
        
        ;-- Allocate line buffer
        buffer: allocate 512
        idx: 0
        lines: 0
        
        ;-- Read until we have 10 complete lines
        while [lines < 10] [
            byte-val: serial-read-byte port
            
            if byte-val >= 0 [
                either byte-val = 10 [  ;-- LF (newline)
                    buffer/idx: #"^(00)"  ;-- null terminate
                    if idx > 0 [
                        print ["Line " lines + 1 ": " as c-string! buffer lf]
                        lines: lines + 1
                    ]
                    idx: 0
                ][
                    if byte-val <> 13 [  ;-- ignore CR
                        if idx < 500 [
                            buffer/idx: as byte! byte-val
                            idx: idx + 1
                        ]
                    ]
                ]
            ]
        ]
        
        free buffer
        print [lf "Done! Total bytes received: " serial-bytes-received port lf]
        
    ][
        print ["Error: Config failed" lf]
    ]
    
    serial-close port
    
][
    print ["Error: " serial-error-string result lf]
]

serial-free port
