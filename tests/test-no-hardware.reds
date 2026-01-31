Red/System [
    Title:   "REDSerial Unit Test"
    Author:  "ANLACO"
    File:    %test-no-hardware.reds
    Purpose: {
        Test REDSerial library without requiring actual hardware.
        Tests: memory allocation, configuration, error handling.
    }
]

#include %../system/serial-api.reds

;-- ============================================================================
;-- Test Helpers
;-- ============================================================================

tests-passed: 0
tests-failed: 0

test-pass: func [name [c-string!]][
    tests-passed: tests-passed + 1
    print ["  [PASS] " name lf]
]

test-fail: func [name [c-string!] reason [c-string!]][
    tests-failed: tests-failed + 1
    print ["  [FAIL] " name " - " reason lf]
]

;-- ============================================================================
;-- Tests
;-- ============================================================================

print ["REDSerial Unit Tests (No Hardware)" lf]
print ["===================================" lf lf]

;-- Variables
port: as serial-port! 0
result: 0
str: as c-string! 0

;-- Test 1: serial-new
print ["Test 1: Memory Allocation" lf]
port: serial-new
either port <> null [
    test-pass "serial-new allocates memory"
][
    test-fail "serial-new allocates memory" "returned null"
]

;-- Test 2: Default values
print [lf "Test 2: Default Values" lf]
either port/baudrate = 9600 [
    test-pass "default baudrate is 9600"
][
    test-fail "default baudrate is 9600" "wrong value"
]

either port/databits = 8 [
    test-pass "default databits is 8"
][
    test-fail "default databits is 8" "wrong value"
]

either port/parity = PARITY_NONE [
    test-pass "default parity is NONE"
][
    test-fail "default parity is NONE" "wrong value"
]

either port/stopbits = STOPBITS_1 [
    test-pass "default stopbits is 1"
][
    test-fail "default stopbits is 1" "wrong value"
]

either port/flowcontrol = FLOW_NONE [
    test-pass "default flowcontrol is NONE"
][
    test-fail "default flowcontrol is NONE" "wrong value"
]

either not port/is-open [
    test-pass "port starts closed"
][
    test-fail "port starts closed" "port is open"
]

;-- Test 3: serial-is-open? on closed port
print [lf "Test 3: State Checking" lf]
either not serial-is-open? port [
    test-pass "serial-is-open? returns false for new port"
][
    test-fail "serial-is-open? returns false for new port" "returned true"
]

;-- Test 4: Error on invalid device
print [lf "Test 4: Error Handling" lf]
result: serial-open port "/dev/nonexistent_device_12345"
either result = SERIAL_ERROR_OPEN [
    test-pass "serial-open fails on invalid device"
][
    test-fail "serial-open fails on invalid device" "wrong error code"
]

either not port/is-open [
    test-pass "port stays closed after failed open"
][
    test-fail "port stays closed after failed open" "port is open"
]

;-- Test 5: Error strings
print [lf "Test 5: Error Strings" lf]
str: serial-error-string SERIAL_OK
either str <> null [
    test-pass "SERIAL_OK returns a string"
    print ["    -> " str lf]
][
    test-fail "SERIAL_OK returns a string" "returned null"
]

str: serial-error-string SERIAL_ERROR_OPEN
either str <> null [
    test-pass "SERIAL_ERROR_OPEN returns a string"
    print ["    -> " str lf]
][
    test-fail "SERIAL_ERROR_OPEN returns a string" "returned null"
]

;-- Test 6: NULL handling
print [lf "Test 6: NULL Safety" lf]
either not serial-is-open? null [
    test-pass "serial-is-open? handles null"
][
    test-fail "serial-is-open? handles null" "crashed or wrong value"
]

either (serial-last-error null) = SERIAL_ERROR_INVALID [
    test-pass "serial-last-error handles null"
][
    test-fail "serial-last-error handles null" "wrong return"
]

either (serial-available null) = 0 [
    test-pass "serial-available handles null"
][
    test-fail "serial-available handles null" "wrong return"
]

;-- Test 7: Timeout setting on closed port
print [lf "Test 7: Configuration Before Open" lf]
result: serial-set-timeout port 500 500
either result = SERIAL_OK [
    test-pass "serial-set-timeout works on closed port"
][
    test-fail "serial-set-timeout works on closed port" "returned error"
]

either port/timeout-read = 500 [
    test-pass "timeout-read value stored"
][
    test-fail "timeout-read value stored" "wrong value"
]

;-- Cleanup
print [lf "Test 8: Cleanup" lf]
serial-free port
test-pass "serial-free completed"

;-- Summary
print [lf "===================================" lf]
print ["Results: " tests-passed " passed, " tests-failed " failed" lf]

either tests-failed = 0 [
    print ["ALL TESTS PASSED!" lf]
][
    print ["SOME TESTS FAILED" lf]
]
