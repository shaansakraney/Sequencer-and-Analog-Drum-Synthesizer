initialize:
$addi $r9, $r0, 1
$addi $r4, $r0, 62500
$addi $r5, $r0, 6187500

layerShifts:
addi $r15, $r0, 1
bne $r11, $r15, 6
nop
nop
addi $r16, $r0, 1
bne $r9, $r16, 5
nop
nop
j afterShiftRight
nop
nop
sra $r9, $r9, 1
afterShiftRight:

bne $r12, $r15, 6
nop
nop
addi $r16, $r0, 2
bne $r9, $r16, 5
nop
nop
j afterShiftLeft
nop
nop
sll $r9, $r9, 1
afterShiftLeft:

noteSavingLogic:
addi $r15, $r0, 1
bne $r13, $r15, 6
nop
nop
bne $r15, $r9, 6
nop
nop
addi $r1, $r10, 0
j afterNoteSavingLogic
nop
nop
addi $r2, $r10, 0
afterNoteSavingLogic:

playMusic:
addi $r15, $r0, 1
bne $r14, $r15, 5
nop
nop
j playIsGood
nop
nop
j endOfPlayMusic
nop
nop

playIsGood:
addi $r7, $r1, 0
addi $r8, $r2, 0

addi $r6, $r0, 0
addi $r16, $r0, 7

processTick:
and $r17, $r15, $r7
and $r18, $r15, $r8
bne $r17, $r15, 3
nop
nop
addi $r29, $r0, 1
bne $r18, $r15, 3
nop
nop
addi $r29, $r29, 2

addi $r3, $r0, 0
addi $r3, $r3, 1
blt $r3, $r4, -2
nop
nop

addi $r29, $r