Red/System [
    Title:   "REDSerial ESP32 ADC Reader"
    Author:  "ANLACO"
    File:    %esp32-adc.reds
    Purpose: {
        Read ADC data from ESP32 continuously.
    }
]

#include %../system/serial-api.reds

;-- Variables
port:       as serial-port! 0
result:     0
avail:      0
bytes-read: 0
buffer:     as byte-ptr! 0
i:          0
device:     "/dev/ttyUSB0"

print ["REDSerial - ESP32 ADC Reader" lf]
print ["============================" lf lf]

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
    
    ;-- Configure: 115200 8N1 (típico para ESP32)
    result: serial-configure port 115200 8 PARITY_NONE STOPBITS_1 FLOW_NONE
    
    either result = SERIAL_OK [
        print ["Configured: 115200 8N1" lf]
        print ["Reading ADC data (Ctrl+C to stop)..." lf lf]
        
        ;-- Flush any old data
        serial-flush-input port
        
        ;-- Allocate buffer
        buffer: allocate 1024
        
        ;-- Read loop - 20 iterations
        i: 0
        while [i < 20] [
            ;-- Check available
            avail: serial-available port
            
            if avail > 0 [
                ;-- Read what's available (max 1023)
                if avail > 1023 [avail: 1023]
                bytes-read: serial-read port buffer avail
                
                if bytes-read > 0 [
                    buffer/bytes-read: #"^(00)"  ;-- null terminate
                    print [as c-string! buffer]
                    i: i + 1
                ]
            ]
            
            ;-- Small delay equivalent (read with no data acts as delay)
            if avail = 0 [
                bytes-read: serial-read port buffer 1
            ]
        ]
        
        free buffer
        print [lf lf "Done! Read " serial-bytes-received port " bytes total" lf]
        
    ][
        print ["Error: Config failed" lf]
    ]
    
    serial-close port
    
][
    print ["Error: " serial-error-string result lf]
]

serial-free port
