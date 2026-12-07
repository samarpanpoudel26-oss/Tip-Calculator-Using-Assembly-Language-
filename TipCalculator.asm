
TITLE Tip Calculator Using Assembly Language

; Group Members:
; Samarpan Poudel
; Ritik Pandey
; Bigyan Timalsina
;
; 32-bit x86 Assembly Language
; MASM and Irvine32 Library

INCLUDE Irvine32.inc

.data

; =====================================
; USER INTERFACE MESSAGES
; =====================================

headerMsg BYTE "================================================",0
lineMsg BYTE "------------------------------------------------",0
titleMsg BYTE "                 TIP CALCULATOR",0

choiceMsg BYTE "Enter your choice: ",0
billPrompt BYTE "Enter your total bill amount: $",0
invalidMsg BYTE "Invalid input. Please try again.",0

; =====================================
; SERVICE EXPERIENCE MESSAGES
; =====================================

servicePrompt BYTE "How did you like our service?",0

service1 BYTE "1. Satisfactory (Can be improved)",0
service2 BYTE "2. Good",0
service3 BYTE "3. Very Good",0
service4 BYTE "4. Excellent",0

recommendMsg BYTE "% tip is recommended based on your experience.",0

; =====================================
; TIP MENU MESSAGES
; =====================================

tipMenuTitle BYTE "            SELECT TIP PERCENTAGE",0

tipOption1 BYTE "1. 10% (",0
tipOption2 BYTE "2. 15% (",0
tipOption3 BYTE "3. 20% (",0
tipOption4 BYTE "4. 25% (",0
tipOption5 BYTE "5. Custom Tip Percentage",0
tipOption6 BYTE "6. No Tip ($0.00)",0

closeBracket BYTE ")",0

customPrompt BYTE "Enter custom tip percentage (0-100): ",0
peoplePrompt BYTE "Enter number of people: ",0

; =====================================
; RESULT MESSAGES
; =====================================

resultTitle BYTE "                  BILL SUMMARY",0

billMsg BYTE "Original Bill:       ",0
percentMsg BYTE "Tip Percentage:      ",0
tipMsg BYTE "Tip Amount:          ",0
totalMsg BYTE "Total Bill:          ",0
peopleMsg BYTE "Number of People:    ",0
shareMsg BYTE "Base Share:          ",0
remainderMsg BYTE "Remaining Cents:     ",0

equalMsg BYTE "Everyone pays:       ",0

personText BYTE " person pays ",0
peopleText BYTE " people pay ",0
eachText BYTE " each.",0

; =====================================
; REPEAT AND EXIT MESSAGES
; =====================================

repeatMsg BYTE "Would you like to calculate another bill?",0

yesMsg BYTE "1. Calculate Another Bill",0
noMsg BYTE "2. Quit Program",0

exitMsg BYTE "Thank you for using the Tip Calculator. Have a great day!",0

; =====================================
; PROGRAM VARIABLES
; =====================================

billAmount DWORD ?
billDollars DWORD ?
billCents DWORD ?

tipPercent DWORD ?
tipAmount DWORD ?
totalAmount DWORD ?

serviceChoice DWORD ?
recommendedTip DWORD ?

numPeople DWORD ?
personShare DWORD ?
remainingCents DWORD ?

; Buffer for decimal bill input
inputBuffer BYTE 80 DUP(0)

.code

; =====================================
; MAIN PROCEDURE
; =====================================

main PROC

StartCalculation:

    call Clrscr
    call DisplayHeader

    ; Get total bill amount
    call GetBillAmount

    ; Ask about customer experience
    call GetServiceExperience

    ; Display calculated tip options
    call GetTipPercentage

    ; Perform final calculations
    call CalculateTip
    call CalculateTotal

    ; Split the bill
    call GetNumberOfPeople
    call SplitBill

    ; Display final summary
    call DisplayResults

RepeatCalculation:

    call Crlf

    mov edx, OFFSET repeatMsg
    call WriteString
    call Crlf
    call Crlf

    mov edx, OFFSET yesMsg
    call WriteString
    call Crlf

    mov edx, OFFSET noMsg
    call WriteString
    call Crlf
    call Crlf

    mov edx, OFFSET choiceMsg
    call WriteString

    call ReadInt
    jo InvalidRepeatChoice

    cmp eax, 1
    je StartCalculation

    cmp eax, 2
    je ExitProgram

InvalidRepeatChoice:

    call DisplayError
    jmp RepeatCalculation

ExitProgram:

    call Crlf

    mov edx, OFFSET exitMsg
    call WriteString
    call Crlf

    exit

main ENDP


; =====================================
; DISPLAY HEADER
; =====================================

DisplayHeader PROC

    mov edx, OFFSET headerMsg
    call WriteString
    call Crlf

    mov edx, OFFSET titleMsg
    call WriteString
    call Crlf

    mov edx, OFFSET headerMsg
    call WriteString
    call Crlf
    call Crlf

    ret

DisplayHeader ENDP


; =====================================
; DISPLAY ERROR MESSAGE
; =====================================

DisplayError PROC

    mov edx, OFFSET invalidMsg
    call WriteString
    call Crlf

    ret

DisplayError ENDP


; =====================================
; GET BILL AMOUNT
;
; Accept decimal input such as:
; 85.50
; 100
; 12.5
; 0.75
;
; Convert input into integer cents.
; =====================================

GetBillAmount PROC USES eax ebx ecx edx esi

ReadBill:

    mov edx, OFFSET billPrompt
    call WriteString

    mov edx, OFFSET inputBuffer
    mov ecx, SIZEOF inputBuffer - 1
    call ReadString

    ; Reject empty or oversized input
    cmp eax, 0
    je InvalidBill

    cmp eax, SIZEOF inputBuffer - 1
    jae InvalidBill

    ; Reset values
    mov billDollars, 0
    mov billCents, 0

    mov esi, OFFSET inputBuffer
    mov eax, 0

    ; Require at least one dollar digit
    mov bl, [esi]

    cmp bl, '0'
    jb InvalidBill

    cmp bl, '9'
    ja InvalidBill

; -------------------------------------
; Process dollar portion
; -------------------------------------

ParseDollars:

    mov bl, [esi]

    ; Check for end of string
    cmp bl, 0
    je FinishDollars

    ; Check for decimal point
    cmp bl, '.'
    je DecimalFound

    ; Validate digit
    cmp bl, '0'
    jb InvalidBill

    cmp bl, '9'
    ja InvalidBill

    ; Convert ASCII character to integer
    movzx ebx, bl
    sub ebx, '0'

    ; Previous value * 10 + new digit
    imul eax, eax, 10
    add eax, ebx

    ; Maximum allowed dollars
    cmp eax, 100000
    ja InvalidBill

    inc esi
    jmp ParseDollars

FinishDollars:

    mov billDollars, eax
    jmp ConvertToCents

; -------------------------------------
; Process decimal portion
; -------------------------------------

DecimalFound:

    mov billDollars, eax

    ; Move past decimal point
    inc esi

    mov eax, 0
    mov ecx, 0

ParseCents:

    mov bl, [esi]

    cmp bl, 0
    je FinishCents

    ; Validate digit
    cmp bl, '0'
    jb InvalidBill

    cmp bl, '9'
    ja InvalidBill

    ; Allow maximum two decimal digits
    cmp ecx, 2
    jae InvalidBill

    ; Convert ASCII character to integer
    movzx ebx, bl
    sub ebx, '0'

    imul eax, eax, 10
    add eax, ebx

    inc ecx
    inc esi

    jmp ParseCents

FinishCents:

    ; Reject decimal point without digits
    cmp ecx, 0
    je InvalidBill

    ; Example: 12.5 becomes 12.50
    cmp ecx, 1
    jne StoreCents

    imul eax, eax, 10

StoreCents:

    mov billCents, eax

; -------------------------------------
; Convert entire amount to cents
; -------------------------------------

ConvertToCents:

    mov eax, billDollars
    mov ebx, 100
    mul ebx

    add eax, billCents

    ; Reject zero bill
    cmp eax, 0
    je InvalidBill

    mov billAmount, eax

    ret

InvalidBill:

    call DisplayError
    jmp ReadBill

GetBillAmount ENDP


; =====================================
; GET SERVICE EXPERIENCE
;
; 1. Satisfactory = 10%
; 2. Good         = 15%
; 3. Very Good    = 20%
; 4. Excellent    = 25%
; =====================================

GetServiceExperience PROC

ServiceMenu:

    call Crlf

    mov edx, OFFSET servicePrompt
    call WriteString
    call Crlf
    call Crlf

    mov edx, OFFSET service1
    call WriteString
    call Crlf

    mov edx, OFFSET service2
    call WriteString
    call Crlf

    mov edx, OFFSET service3
    call WriteString
    call Crlf

    mov edx, OFFSET service4
    call WriteString
    call Crlf
    call Crlf

    mov edx, OFFSET choiceMsg
    call WriteString

    call ReadInt
    jo InvalidService

    ; Validate service choice
    cmp eax, 1
    jl InvalidService

    cmp eax, 4
    jg InvalidService

    mov serviceChoice, eax

    ; Recommended tip = choice * 5 + 5
    mov ebx, 5
    mul ebx
    add eax, 5

    mov recommendedTip, eax

    ret

InvalidService:

    call DisplayError
    jmp ServiceMenu

GetServiceExperience ENDP


; =====================================
; DISPLAY TIP PREVIEW
;
; Receives:
; EAX = Tip percentage
; EDX = Tip option message address
;
; Example output:
; 1. 10% ($8.55)
; =====================================

DisplayTipPreview PROC USES eax edx

    mov tipPercent, eax

    ; Display option text
    call WriteString

    ; Calculate corresponding tip
    call CalculateTip

    ; Display calculated amount
    mov eax, tipAmount
    call DisplayMoney

    mov edx, OFFSET closeBracket
    call WriteString
    call Crlf

    ret

DisplayTipPreview ENDP


; =====================================
; GET TIP PERCENTAGE
; =====================================

GetTipPercentage PROC

TipMenu:

    call Crlf

    mov edx, OFFSET lineMsg
    call WriteString
    call Crlf

    mov edx, OFFSET tipMenuTitle
    call WriteString
    call Crlf

    mov edx, OFFSET lineMsg
    call WriteString
    call Crlf
    call Crlf

    ; Display 10% with calculated amount
    mov eax, 10
    mov edx, OFFSET tipOption1
    call DisplayTipPreview

    ; Display 15% with calculated amount
    mov eax, 15
    mov edx, OFFSET tipOption2
    call DisplayTipPreview

    ; Display 20% with calculated amount
    mov eax, 20
    mov edx, OFFSET tipOption3
    call DisplayTipPreview

    ; Display 25% with calculated amount
    mov eax, 25
    mov edx, OFFSET tipOption4
    call DisplayTipPreview

    ; Display custom option
    mov edx, OFFSET tipOption5
    call WriteString
    call Crlf

    ; Display no-tip option
    mov edx, OFFSET tipOption6
    call WriteString
    call Crlf
    call Crlf

    ; Display recommended percentage
    mov eax, recommendedTip
    call WriteDec

    mov edx, OFFSET recommendMsg
    call WriteString
    call Crlf
    call Crlf

    ; Get customer's final selection
    mov edx, OFFSET choiceMsg
    call WriteString

    call ReadInt
    jo InvalidTipChoice

    cmp eax, 1
    je Tip10

    cmp eax, 2
    je Tip15

    cmp eax, 3
    je Tip20

    cmp eax, 4
    je Tip25

    cmp eax, 5
    je CustomTip

    cmp eax, 6
    je NoTip

InvalidTipChoice:

    call DisplayError
    jmp TipMenu

Tip10:

    mov tipPercent, 10
    ret

Tip15:

    mov tipPercent, 15
    ret

Tip20:

    mov tipPercent, 20
    ret

Tip25:

    mov tipPercent, 25
    ret

CustomTip:

    mov edx, OFFSET customPrompt
    call WriteString

    call ReadInt
    jo InvalidCustomTip

    ; Validate custom tip percentage
    cmp eax, 0
    jl InvalidCustomTip

    cmp eax, 100
    jg InvalidCustomTip

    mov tipPercent, eax

    ret

InvalidCustomTip:

    call DisplayError
    jmp CustomTip

NoTip:

    mov tipPercent, 0

    ret

GetTipPercentage ENDP


; =====================================
; CALCULATE TIP WITH MONETARY ROUNDING
;
; Tip = (Bill * Percentage + 50) / 100
; =====================================

CalculateTip PROC USES eax ebx edx

    mov eax, billAmount
    mov ebx, tipPercent

    ; Multiply bill by tip percentage
    mul ebx

    ; Round to nearest cent
    add eax, 50
    adc edx, 0

    ; Divide by 100
    mov ebx, 100
    div ebx

    ; Store rounded tip
    mov tipAmount, eax

    ret

CalculateTip ENDP


; =====================================
; CALCULATE TOTAL BILL
;
; Total = Original Bill + Tip
; =====================================

CalculateTotal PROC USES eax

    mov eax, billAmount
    add eax, tipAmount

    mov totalAmount, eax

    ret

CalculateTotal ENDP


; =====================================
; GET NUMBER OF PEOPLE
; =====================================

GetNumberOfPeople PROC

ReadPeople:

    call Crlf

    mov edx, OFFSET peoplePrompt
    call WriteString

    call ReadInt
    jo InvalidPeople

    ; Validate number of people
    cmp eax, 1
    jl InvalidPeople

    cmp eax, 1000
    jg InvalidPeople

    mov numPeople, eax

    ret

InvalidPeople:

    call DisplayError
    jmp ReadPeople

GetNumberOfPeople ENDP


; =====================================
; SPLIT BILL
;
; EAX = Quotient
; EDX = Remainder
; =====================================

SplitBill PROC USES eax ebx edx

    mov eax, totalAmount

    ; Clear upper part of dividend
    mov edx, 0

    mov ebx, numPeople

    div ebx

    ; Store amount each person pays
    mov personShare, eax

    ; Store extra cents to distribute
    mov remainingCents, edx

    ret

SplitBill ENDP


; =====================================
; DISPLAY MONEY
;
; Receives: EAX = Amount in cents
;
; Example:
; 8550 becomes $85.50
; 1205 becomes $12.05
; =====================================

DisplayMoney PROC USES eax ebx edx

    mov edx, 0
    mov ebx, 100

    div ebx

    ; EAX contains dollars
    ; EDX contains cents

    ; Save dollars and cents
    push edx
    push eax

    ; Display dollar sign
    mov al, '$'
    call WriteChar

    ; Display dollars
    pop eax
    call WriteDec

    ; Display decimal point
    mov al, '.'
    call WriteChar

    ; Retrieve cents
    pop eax

    ; Add leading zero if necessary
    cmp eax, 10
    jae DisplayCents

    push eax

    mov al, '0'
    call WriteChar

    pop eax

DisplayCents:

    call WriteDec

    ret

DisplayMoney ENDP


; =====================================
; DISPLAY PERSON OR PEOPLE
;
; Receives: EAX = Number of people
; =====================================

DisplayPersonCount PROC USES eax edx

    push eax
    call WriteDec
    pop eax

    cmp eax, 1
    je SingularPerson

    mov edx, OFFSET peopleText
    call WriteString

    ret

SingularPerson:

    mov edx, OFFSET personText
    call WriteString

    ret

DisplayPersonCount ENDP


; =====================================
; DISPLAY FINAL RESULTS
; =====================================

DisplayResults PROC

    call Crlf

    mov edx, OFFSET headerMsg
    call WriteString
    call Crlf

    mov edx, OFFSET resultTitle
    call WriteString
    call Crlf

    mov edx, OFFSET headerMsg
    call WriteString
    call Crlf
    call Crlf

    ; ---------------------------------
    ; Display original bill
    ; ---------------------------------

    mov edx, OFFSET billMsg
    call WriteString

    mov eax, billAmount
    call DisplayMoney
    call Crlf

    ; ---------------------------------
    ; Display tip percentage
    ; ---------------------------------

    mov edx, OFFSET percentMsg
    call WriteString

    mov eax, tipPercent
    call WriteDec

    mov al, '%'
    call WriteChar
    call Crlf

    ; ---------------------------------
    ; Display tip amount
    ; ---------------------------------

    mov edx, OFFSET tipMsg
    call WriteString

    mov eax, tipAmount
    call DisplayMoney
    call Crlf

    ; ---------------------------------
    ; Display total bill
    ; ---------------------------------

    mov edx, OFFSET totalMsg
    call WriteString

    mov eax, totalAmount
    call DisplayMoney
    call Crlf

    ; ---------------------------------
    ; Display number of people
    ; ---------------------------------

    mov edx, OFFSET peopleMsg
    call WriteString

    mov eax, numPeople
    call WriteDec
    call Crlf

    ; ---------------------------------
    ; Display base share
    ; ---------------------------------

    mov edx, OFFSET shareMsg
    call WriteString

    mov eax, personShare
    call DisplayMoney
    call Crlf

    ; ---------------------------------
    ; Display remaining cents
    ; ---------------------------------

    mov edx, OFFSET remainderMsg
    call WriteString

    mov eax, remainingCents
    call WriteDec
    call Crlf
    call Crlf

    ; ---------------------------------
    ; Check for equal division
    ; ---------------------------------

    cmp remainingCents, 0
    je EqualPayment

    ; ---------------------------------
    ; People paying one extra cent
    ; ---------------------------------

    mov eax, remainingCents
    call DisplayPersonCount

    mov eax, personShare
    add eax, 1
    call DisplayMoney

    mov edx, OFFSET eachText
    call WriteString
    call Crlf

    ; ---------------------------------
    ; People paying the normal share
    ; ---------------------------------

    mov eax, numPeople
    sub eax, remainingCents
    call DisplayPersonCount

    mov eax, personShare
    call DisplayMoney

    mov edx, OFFSET eachText
    call WriteString
    call Crlf

    jmp FinishResults

EqualPayment:

    mov edx, OFFSET equalMsg
    call WriteString

    mov eax, personShare
    call DisplayMoney
    call Crlf

FinishResults:

    mov edx, OFFSET headerMsg
    call WriteString
    call Crlf

    ret

DisplayResults ENDP

END main
