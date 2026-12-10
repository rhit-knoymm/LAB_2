; Lab 2 - digital output template
;
; description:  Lab 2 code
; modified-by:  Mason Knoy
; last-modified:  12/10/2026

; TODO  add copy-paste of configuration code here (w/ include of xc.inc at end)
;   - set CONFIG1:External Oscillator Selection = Oscillator not enabled
;   - set CONFIG1:Reset Oscillator Selection = HFINTOSC with HFFRQ = 4 MHz and CDIV = 4:1
;   - set CONFIG5:WDT operating mode = WDT Disabled; SEN is ignored
;   all other configurations may be left at default setting
; PIC18F56Q24 Configuration Bit Settings

; Assembly source line config statements
    
GLOBAL _resetVec    ; Declare 'resetVec' as globally accessible symbol

; CONFIG1
  CONFIG  FEXTOSC = OFF         ; External Oscillator Selection (Oscillator not enabled.)
  CONFIG  RSTOSC = HFINTOSC_1MHZ; Reset Oscillator Selection (HFINTOSC with HFFRQ = 4 MHz and CDIV = 4:1)

; CONFIG2
  CONFIG  CLKOUTEN = OFF        ; Clock out Enable bit (CLKOUT function is disabled)
  CONFIG  PR1WAY = ON           ; PRLOCKED One-Way Set Enable bit (PRLOCKED bit can be cleared and set only once)
  CONFIG  BBEN = OFF            ; Boot Block enable bit (Boot block disabled)
  CONFIG  CSWEN = ON            ; Clock Switch Enable bit (Writing to NOSC and NDIV is allowed)
  CONFIG  ZCD2 = OFF            ; ZCD2 Disable bit (ZCD2 module is disabled. ZCD2 can be enabled by setting the ZCDSEN bit of ZCDCON)
  CONFIG  FCMEN = ON            ; Fail-Safe Clock Monitor Enable bit (Fail-Safe Clock Monitor enabled)
  CONFIG  FCMENP = ON           ; Fail-Safe Clock Monitor - Primary XTAL Enable bit (Fail-Safe Clock Monitor enabled; timer will flag FSCMP bit and OSFIF interrupt on EXTOSC failure.)
  CONFIG  FCMENS = ON           ; Fail-Safe Clock Monitor - Secondary XTAL Enable bit (Fail-Safe Clock Monitor enabled; timer will flag FSCMP bit and OSFIF interrupt on SOSC failure.)

; CONFIG3
  CONFIG  MCLRE = EXTMCLR       ; MCLR Enable bit (If LVP = 0, MCLR pin is MCLR; If LVP = 1, RE3 pin function is MCLR )
  CONFIG  PWRTS = PWRT_OFF      ; Power-up timer selection bits (PWRT is disabled)
  CONFIG  MVECEN = ON           ; Multi-vector enable bit (Multi-vector enabled, Vector table used for interrupts)
  CONFIG  IVT1WAY = ON          ; IVTLOCK bit One-way set enable bit (IVTLOCKED bit can be cleared and set only once)
  CONFIG  LPBOREN = OFF         ; Low Power BOR Enable bit (Low-Power BOR disabled)
  CONFIG  BOREN = ON            ; Brown-out Reset Enable bits (Brown-out Reset enabled , SBOREN bit is ignored)

; CONFIG4
  CONFIG  BORV = VBOR_1P9       ; Brown-out Reset Voltage Selection bits (Brown-out Reset Voltage (VBOR) set to 1.9V)
  CONFIG  ZCD1 = OFF            ; ZCD1 Disable bit (ZCD1 module is disabled. ZCD1 can be enabled by setting the ZCDSEN bit of ZCDCON)
  CONFIG  PPS1WAY = ON          ; PPSLOCK bit One-Way Set Enable bit (PPSLOCKED bit can be cleared and set only once; PPS registers remain locked after one clear/set cycle)
  CONFIG  STVREN = ON           ; Stack Full/Underflow Reset Enable bit (Stack full/underflow will cause Reset)
  CONFIG  LVP = ON              ; Low Voltage Programming Enable bit (Low voltage programming enabled. MCLR/VPP pin function is MCLR. MCLRE configuration bit is ignored)
  CONFIG  DEBUG = OFF           ; Background Debugger (Background Debugger disabled)
  CONFIG  XINST = OFF           ; Extended Instruction Set Enable bit (Extended Instruction Set and Indexed Addressing Mode disabled)

; CONFIG5
  CONFIG  WDTCPS = WDTCPS_31    ; WDT Period selection bits (Divider ratio 1:65536; software control of WDTPS)
  CONFIG  WDTE = OFF            ; WDT operating mode (WDT Disabled; SEN is ignored)

; CONFIG6
  CONFIG  WDTCWS = WDTCWS_7     ; WDT Window Select bits (window always open (100%); software control; keyed access not required)
  CONFIG  WDTCCS = SC           ; WDT input clock selector (Software Control)

; CONFIG7
; BBSIZE = No Setting

; CONFIG9
  CONFIG  WRTB = OFF            ; Boot Block Write Protection bit (Boot Block not Write protected)
  CONFIG  WRTC = OFF            ; Configuration Register Write Protection bit (Configuration registers not Write protected)
  CONFIG  WRTD = OFF            ; Data EEPROM Write Protection bit (Data EEPROM not Write protected)
  CONFIG  WRTSAF = OFF          ; SAF Write protection bit (SAF not Write Protected)
  CONFIG  WRTAPP = OFF          ; Application Block write protection bit (Application Block not write protected)

; CONFIG10
  CONFIG  CP = OFF              ; PFM Code Protection bit (PFM code protection disabled)

; CONFIG11
  CONFIG  CPD = OFF             ; Data EEPROM Code Protection bit (Data EEPROM code protection disabled)

// config statements should precede project file includes.
#include <xc.inc>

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
#define CONSTANT_LABEL_A 0x1F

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
    
    movlw LED_CLEAR_BITMASK ; setting up the top 4 bits to be output
    banksel TRISD
    andwf TRISD f, b
    
    movlw LED_CLEAR_BITMASK ; setting up the top 4 bits to be push-pull
    banksel ODCOND
    andwf ODCOND f, b


    ; --- Main Application Loop ---
    
mainLoop:               ; infinite loop
    ; TODO  initialize counting loop (see next TODO)
    ;   [it is okay if mainLoop IS the counting loop]
    movlw 0x10 ; gets f to be 0001000
    banksel LATD ; gets register D
    addwf LATD ; adds f with registor D
    
    ; TODO  make a counting loop which cycles through all 16 possible values 
    ;   on RD7-4 (0->15); update binary output on LEDs by writing to LATD.
    ;   This loop goes inside main loop (or main loop could be counting loop)
    
    ; TODO  delay for 500 ms at each value (instruction cycle will be 4us).
    ;   Create loop here inside of counting loop. 
    ;   Initialize delay counter before delay loop
    delayloop:
    movlw 0x0F ; initialize the count
    movwf 0x2A ; move the initialize into f
    decf 0x0F ; decrement f by 1
    BNZ delayloop; loop until f is 0
    ; TODO complete counting loop (if any additional steps necessary)
        
    goto mainLoop       ; end of infinite loop

; END indicates the end of the assembly source file
; the label after END indicates the reset location
END _resetVec
