; Lab 2 - digital output template
; 
; TODO  add header to all source files (then remove this line)
; description:  TODO  add description of program here
; modified-by:  TODO  add name here
; last-modified:  TODO  add date of last modification here

; TODO  add copy-paste of configuration code here (w/ include of xc.inc at end)
;   - set CONFIG1:External Oscillator Selection = Oscillator not enabled
;   - set CONFIG1:Reset Oscillator Selection = HFINTOSC with HFFRQ = 4 MHz and CDIV = 4:1
;   - set CONFIG5:WDT operating mode = WDT Disabled; SEN is ignored
;   all other configurations may be left at default setting


GLOBAL _resetVec    ; Declare 'resetVec' as globally accessible symbol

; --- Program Sections (Psects) ---
; All code and data in PIC-AS must be placed into a psect
; For PIC18 devices, program memory psects must specify 'reloc=2'
; because instructions are word-aligned

PSECT resetVec,class=CODE,reloc=2 ; Define the reset vector psect

_resetVec:
  goto _main        ; Jump to the main application entry point after reset

; Define a program data variable to store counter for delay 
;   - set as GLOBAL to make it visible to debugger
;   - allocate storage in common (Access bank) memory
GLOBAL delayCnt

; These are bitmasks which can be used for clearing/setting bits related to the
;   upper 4 pins of Port D
#define	    LED_SET_BITMASK     0xF0
#define	    LED_CLEAR_BITMASK   0x0F

PSECT udata_acs     ; Use pre-defined 'udata_acs' psect for Access Bank memory
delayCnt:
    DS  2           ; Reserve 2-byte storage (delayCnt is 16-bit) in Access Bank

; TODO define a constant value (or values) to be used when initializing delay
;   counter. Can be accomplished using #define or EQU. Examples:
; CONSTANT_LABEL_A       EQU     0x1F
; #define    CONSTANT_LABEL_B    0x2E


GLOBAL _main        ; Declare 'main' as globally accessible symbol

PSECT code          ; Use pre-defined 'code' psect for main

; --- Main Application Entry Point ---
_main:
    ; --- Initialize System ---
    ; See Chapter 19. I/O Ports of data sheet
    ; TODO  configure upper 4 pins of Port D as push-pull drive digital outputs
    ;   this first example initializes the outputs to logic low output using 
    ;   read-modify-write method to mask multiple bits at once; alternatively, 
    ;   each bit could be cleared individually using 'bcf' instructions
    movlw   LED_CLEAR_BITMASK   ; load W with bitmask to clear upper 4 bits
    banksel LATD            ; set Bank Select value for LATx registers (bank 01)
    andwf   LATD, f, b      ; bitwise-AND W with LATD and store result in LATD
    
    movlw LED_CLEAR_BITMASK
    banksel TRISD
    andwf TRISD f, b
    
    movlw LED_CLEAR_BITMASK
    banksel ODCOND
    andwf ODCOND f, b


    ; --- Main Application Loop ---
    
mainLoop:               ; infinite loop
    ; TODO  initialize counting loop (see next TODO)
    ;   [it is okay if mainLoop IS the counting loop]
    
    ; TODO  make a counting loop which cycles through all 16 possible values 
    ;   on RD7-4 (0->15); update binary output on LEDs by writing to LATD.
    ;   This loop goes inside main loop (or main loop could be counting loop)
    
    ; TODO  delay for 500 ms at each value (instruction cycle will be 4us).
    ;   Create loop here inside of counting loop. 
    ;   Initialize delay counter before delay loop
    
    ; TODO complete counting loop (if any additional steps necessary)
    
    goto mainLoop       ; end of infinite loop

; END indicates the end of the assembly source file
; the label after END indicates the reset location
END _resetVec
