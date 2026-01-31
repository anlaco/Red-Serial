Red [
    Title:   "Red-Serial Build Script"
    Author:  "ANLACO"
    File:    %build.red
    Purpose: {
        Compiles all examples and tests into the build/ directory.
        Run from project root: ./redc tools/build.red
    }
]

;-- Configuration
build-dir: %build/

;-- Files to compile
files: [
    ;-- Tests
    %tests/test-no-hardware.reds
    
    ;-- Red/System examples
    %examples/basic.reds
    %examples/esp32-adc.reds
    %examples/esp32-adc-lines.reds
    
    ;-- Red examples
    %examples/example-red.red
]

;-- Create build directory
print "========================================"
print "  Red-Serial Build Script"
print "========================================"
print ""

unless exists? build-dir [
    call/wait/shell "mkdir -p build"
    print ["Created directory:" build-dir]
]

print ["Output directory:" build-dir]
print ""

;-- Compile each file
foreach file files [
    name: copy/part file find/last file #"."
    name: find/last/tail name #"/"
    unless name [name: file]
    
    output: rejoin ["build/" name]
    
    prin ["Compiling:" file "->" output "... "]
    
    ;-- Use call to invoke the compiler
    cmd: rejoin ["./redc -c -o " to-string output " " to-string file]
    call/wait/shell cmd
    
    print "OK"
]

print ""
print "========================================"
print "Build complete!"
print "========================================"