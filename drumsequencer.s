#DATA: Reg 1-8 (time points) (format: 00000…..L1L0)
#DATA: Reg 9 Current Layer ( format: One hot (multiples of 2)ex. 0000…00000100000
#IN: Reg 10 Switches 1-8 (Format: 00000….S7S6S5S4S3S2S1S0)
#And w/ 1, shift right, 8 times
#IN: Reg 11 BTNU - up layer
#IN: Reg 12 BTND - down layer
#IN: Reg 13 BTNC - Save
#When save hit, then Reg 9 updates;
#IN: Reg 14 SWITCH? -  PLAY 
#Can be btnl arbitrary
#OUT: Reg 30: Pin Outputs (format: 0000…..LnL1L0)

#--------------------------------------Layer switching logic---------------------------------
initialize:
addi $r9, $r0, 1            #At the beginning of the code set layer to be layer 1
addi $r4, $r0, 62500        #Set how long the note is on. (250,000 / 4)

addi $r5, $r0, 2829
sll $r5, $r5, 11
addi $r5, $r5, 124
#addi $r5, $r0, 6187500      #Set how long the note is off. (24750000/4)

layerShifts:
addi $r15, $r0, 1           #Initialize register 15 to compare if button is pressed
bne $r11, $r15, afterShiftRight           #If Up Button is not Pressed, branch to jump out of shifting
nop
nop
addi $r16, $r0, 1           #Initialzie register 16 to be equal to 1
bne $r9, $r16, beforeShiftRight             #Only perform shift if the layer is not lowest layer
nop
nop
j afterShiftRight           #Get out of Shifitng
nop
nop
beforeShiftRight:
sra $r9, $r9, 1             #Shift down one layer
afterShiftRight:            #

bne $r12, $r15, afterShiftLeft           #If register down button is not pressed, jump out of loop
nop
nop
addi $r16, $r0, 2            #Initialize register 16 to be equal to 2
bne $r9, $r16, beforeShiftLeft             #Only perform shift left if not on layer 2
nop
nop
j afterShiftLeft            #Skip Shift
nop
nop
beforeShiftLeft:
sll $r9, $r9, 1             #Shift down one
afterShiftLeft: 

#-------------------------------------Note Saving Logic--------------------------------------

#Note Saving Logic: 1. Check is save button pressed, 2. Check the layer to save to, 3. 
noteSavingLogic:        
addi $r15, $r0, 1           #initialzie register 15 to be 1
bne $r13, $r15, afterNoteSavingLogic           #Branch to end of code if not supposed to save   
nop
nop      
bne $r15, $r9, beforeSave            #Branch if on layer 2, Stay if on layer 1 (maybe delete)
nop
nop
addi $r1, $r10, 0
j afterNoteSavingLogic
nop
nop
beforeSave:
addi $r2, $r10, 0
afterNoteSavingLogic:
addi $r20, $r0, 1


#---------------------------------------Play Switch-------------------------------------------
playMusic: 
#Note On
addi $r15, $r0, 1                  #Initialize r15 equals 
addi $r21, $r0, 1
bne $r14, $r15, endOfPlayMusic                    #If play switch not 1, don't play
addi $r22, $r0, 1
nop
nop
addi $r23, $r0, 1

playIsGood:
addi $r24, $r0, 1

addi $r7, $r1, 0                   #Shift through r7 for layer 1
addi $r8, $r2, 0                   #Shift through r7 for layer 2


#Loop through each tick
    addi $r6, $r0, 0                   #Tick Counter (Init)
    addi $r16, $r0, 6                  #Tick Threshold

    processTick:
    addi $r25, $r0, 1

    #Loop through how many cycles note is on
    and $r17, $r15, $r7                #register 17 contains current tick of layer 1
    and $r18, $r15, $r8                #Register 18 contains current tick of layer 2
    bne $r17, $r15, layer2Check                   #If Layer 1 current tick not active, don't activate
    nop
    nop
    addi $r29, $r0, 1                  #Set Bit 0 equal to 1 if layer 1 active on tick
    layer2Check:
    bne $r18, $r15, hitOnTimer                  #If Layer 2 current tick not active, don't activate
    nop
    nop
    addi $r29, $r29, 2                 #Set Bit 1 equal to 1 if layer 2 active on tick

    hitOnTimer:
    addi $r3, $r0, 0                   #Initialzie counter to 0
    iter1:
    addi $r3, $r3, 1                   #Outer Loop (For each Layer)
    blt $r3, $r4, iter1                   #Iterate r4 times
    nop
    nop

    #Loop through how many cycles note is off
    addi $r29, $r0, 0                  #Set output off
    addi $r3, $r0, 0                   #Initialzie coutner to 0
    iter2:
    addi $r3, $r3, 1                   #Outer Loop (For each Layer)
    blt $r3, $r5, iter2                   #Iterate r5 times
    nop
    nop

    sra $r7, $r7, 1                    #Shift to next tick to process
    sra $r8, $r8, 1                    #Shift to next tick to process
    blt $r16, $r6, endOfPlayMusic                   #Get out of loop when counter is greater than 7
    nop
    nop
    addi $r6, $r6, 1
    nop
    nop
    j processTick
    nop
    nop

endOfPlayMusic:
bne $r14, $r15, layerShifts
nop
nop
j playIsGood
nop
nop







