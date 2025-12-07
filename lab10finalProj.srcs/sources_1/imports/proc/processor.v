/**
 * READ THIS DESCRIPTION!
 *
 * This is your processor module that will contain the bulk of your code submission. You are to implement
 * a 5-stage pipelined processor in this module, accounting for hazards and implementing bypasses as
 * necessary.
 *
 * Ultimately, your processor will be tested by a master skeleton, so the
 * testbench can see which controls signal you active when. Therefore, there needs to be a way to
 * "inject" imem, dmem, and regfile interfaces from some external controller module. The skeleton
 * file, Wrapper.v, acts as a small wrapper around your processor for this purpose. Refer to Wrapper.v
 * for more details.
 *
 * As a result, this module will NOT contain the RegFile nor the memory modules. Study the inputs 
 * very carefully - the RegFile-related I/Os are merely signals to be sent to the RegFile instantiated
 * in your Wrapper module. This is the same for your memory elements. 
 *
 *
 */
module processor(
    // Control signals
    clock,                          // I: The master clock
    reset,                          // I: A reset signal

    // Imem
    address_imem,                   // O: The address of the data to get from imem
    q_imem,                         // I: The data from imem

    // Dmem
    address_dmem,                   // O: The address of the data to get or put from/to dmem
    data,                           // O: The data to write to dmem
    wren,                           // O: Write enable for dmem
    q_dmem,                         // I: The data from dmem

    // Regfile
    ctrl_writeEnable,               // O: Write enable for RegFile
    ctrl_writeReg,                  // O: Register to write to in RegFile
    ctrl_readRegA,                  // O: Register to read from port A of RegFile
    ctrl_readRegB,                  // O: Register to read from port B of RegFile
    data_writeReg,                  // O: Data to write to for RegFile
    data_readRegA,                  // I: Data from port A of RegFile
    data_readRegB                   // I: Data from port B of RegFile
	 
	);

	// Control signals
	input clock, reset;
	
	// Imem
    output [31:0] address_imem;
	input [31:0] q_imem;

	// Dmem
	output [31:0] address_dmem, data;
	output wren;
	input [31:0] q_dmem;

	// Regfile
	output ctrl_writeEnable;
	output [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB;
	output [31:0] data_writeReg;
	input [31:0] data_readRegA, data_readRegB;

	/* YOUR CODE STARTS HERE */

    //stalling logic
    wire doingMultDiv;
    wire isStall;



    //control hazards logic
    wire DX_TrueBranch;
    wire jumpTaken;
    wire flush;
    assign flush = DX_TrueBranch || jumpTaken;

    //PC Latch: 
    wire branchorJump;
    wire [31:0] currPC, nextPC, PCplus1, branchorJumpPC;
    
    singleReg PCreg(.dataIn(nextPC), .wEnable(~doingMultDiv && ~isStall), .clk(~clock), .reset(reset), .dataOut(address_imem));

    // FETCH STAGE ///////////////////////
    fullAdder PCincrementer(.data_operandA(address_imem), .data_operandB(32'b1), .ctrl_ALUopcode(5'b0), .ans(PCplus1), .isNotEqual(), .isLessThan(), .overflow());
    assign nextPC = branchorJump ? branchorJumpPC : PCplus1;
    
    /*F/D: must latch the following;
        - address_imem (PC)
        - q_imem (instruction)
    */
    wire [31:0] FDinsn_out, FDpc_out, FDpcStall, FDinsnStall;
    //if DX_TrueBranch, flush insn;
    wire [31:0] FDpcIn, FDinsnIn;
    assign FDpcIn = flush ? 32'b0 : address_imem;
    assign FDinsnIn = flush ? 32'b0 : q_imem;
    singleReg FDlatchPC(.dataIn(FDpcIn), .wEnable(~doingMultDiv && ~isStall), .clk(~clock), .reset(reset), .dataOut(FDpc_out));
    singleReg FDlatchInsn(.dataIn(FDinsnIn), .wEnable(~doingMultDiv && ~isStall), .clk(~clock), .reset(reset), .dataOut(FDinsn_out));

    // DECODE STAGE //////////////////////////////
    wire [31:0] dataFromMem;
    wire [4:0] destWriteReg;
    assign ctrl_writeReg = destWriteReg;

    //
    wire ALUoutputValid, WritebackRegEnable;
    assign ctrl_writeEnable = WritebackRegEnable;
    //add logic for ctrl signals readA, readB, WriteEn, Reset
    wire [4:0] opCode, ALUop, shAmt;
    assign opCode = FDinsn_out[31:27];

    //For bypassing logic: effective RD, RS1, RS2: 
    wire [4:0] RDeffDec, RS1effDec, RS2effDec;
    assign RDeffDec = (opCode == 5'd21) ? 5'd30 : //Setx
                      (opCode == 5'd3 ? 5'd31 :   //JAL
                      (opCode == 5'd0 || opCode == 5'd5 || opCode == 5'd8 ? FDinsn_out[26:22] : //arithmetic or addi or LW
                       5'b0));

    assign RS1effDec = (opCode == 5'd0 || opCode == 5'd5 || opCode == 5'd8 || opCode == 5'd7) ? FDinsn_out[21:17] : //arithmetic or addi or LW or SW
                       ((opCode == 5'd2 || opCode == 5'd4 || opCode == 5'd6) ? FDinsn_out[26:22] : //bne, jr, blt
                       ((opCode == 5'd22) ? 5'd30 : //BEX
                         5'b0));

    assign RS2effDec = (opCode == 5'd0) ? FDinsn_out[16:12] : //arithmetic
                       ((opCode == 5'd2 || opCode == 5'd6) ? FDinsn_out[21:17] : //bne, blt
                        (opCode == 5'd7 ? FDinsn_out[26:22] : //sw
                         5'b0)); 


    wire Rtype, Itype, Jtype, J2type, Decbranch;
    assign Rtype = (opCode == 5'd0);
    assign Itype = (opCode == 5'd5) || (opCode == 5'd2) || (opCode == 5'd6) || (opCode == 5'd7) || (opCode == 5'd8);
    assign Jtype = (opCode == 5'd1) || (opCode == 5'd3) || (opCode == 5'd22) || (opCode == 5'd21);
    assign J2type = (opCode == 5'd4);

    assign Decbranch = (opCode == 5'd2) || (opCode == 5'd6);

    assign ALUop = Rtype ? FDinsn_out[6:2] : 5'b0;
    assign shAmt = Rtype ? FDinsn_out[11:7] : 5'b0;
    assign ctrl_readRegA = (Rtype) ? FDinsn_out[21:17] : ((opCode == 5'd5 || opCode == 5'd7 || opCode == 5'd8) ? FDinsn_out[21:17] : (J2type ? FDinsn_out[26:22] : (Decbranch ? FDinsn_out[26:22] : ((opCode == 5'd22) ? 5'd30 : 5'b0)))); //update wi rest of I and J type
    assign ctrl_readRegB = (Rtype) ? FDinsn_out[16:12] : (Decbranch ? FDinsn_out[21:17] : ((opCode == 5'd22) ? 5'b0 : (opCode == 5'd7 ? FDinsn_out[26:22] : 5'b0))); //update wi rest of I and J type

    wire [31:0] immediate, target;
    assign immediate = Itype ? {{15{FDinsn_out[16]}}, FDinsn_out[16:0]} : 32'b0;
    assign target = Jtype ? {FDpc_out[31:27], FDinsn_out[26:0]} : (J2type ? data_readRegA : 32'b0);
        //STALL LOGIC: 
    
    //assign isStall = (DXinsn_out[31:27] == 5'd8) && ((FDinsn_out[21:17] == DXinsn_out[26:22]) || ((FDinsn_out[16:12] == DXinsn_out[26:22]) && (FDinsn_out[31:27] != 5'd7)));

    assign FDinsnStall = isStall || flush ? 32'b0 : FDinsn_out;
    assign FDpcStall = isStall || flush ? 32'b0 : FDpc_out;

    wire [31:0] sendDataA, sendDataB, sendImm, sendTarget;
    wire [4:0] sendOpcode, sendALUop, sendShamt;
    assign sendDataA = isStall || flush  ? 32'b0 : data_readRegA;
    assign sendDataB = isStall || flush  ? 32'b0 : data_readRegB;
    assign sendImm = isStall || flush  ? 32'b0 : immediate;
    assign sendTarget = isStall || flush ? 32'b0 : target;
    assign sendOpcode = isStall || flush ? 5'b0 : opCode;
    assign sendALUop = isStall || flush  ? 5'b0 : ALUop;
    assign sendShamt = isStall || flush  ? 5'b0 : shAmt; 

    wire [4:0] sendRDdec, sendRS1dec, sendRS2dec;
    assign sendRDdec = isStall || flush ? 5'b0 : RDeffDec;
    assign sendRS1dec = isStall || flush  ? 5'b0 : RS1effDec;
    assign sendRS2dec = isStall || flush  ? 5'b0 : RS2effDec;

    //Stall Logic rewritten: 
    wire [4:0] RDeffex, RS1effex, RS2effex;
    assign isStall = (DXinsn_out[31:27] == 5'd8) && (RDeffex != 5'b0) && ((RS1effDec == RDeffex) || ((RS2effDec == RDeffex) && (FDinsn_out[31:27] != 5'd7)));
    /* D/X: must latch 
        - address_imem (PC)
        - q_imem (instruction)
        - data_readRegA, 
        - data_readRegB
        - immediate
        - ctrl signals (aluOp, )
    */
    wire[31:0] DXinsn_out, DXpc_out, DX_Aout, DX_Bout, DX_immed, DX_target;
    wire [4:0] DX_Areg, DX_Breg;
    wire [4:0] DX_Opcode, DX_ALUop, DX_shamt;
    singleReg DXlatchPC(.dataIn(FDpcStall), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(DXpc_out));
    singleReg DXlatchInsn(.dataIn(FDinsnStall), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(DXinsn_out));
    singleReg DXlatchDataA(.dataIn(sendDataA), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(DX_Aout));
    singleReg DXlatchDataB(.dataIn(sendDataB), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(DX_Bout));
    singleReg DXlatchImm(.dataIn(sendImm), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(DX_immed));
    singleReg DXlatchTarget(.dataIn(sendTarget), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(DX_target));
    paramsingleReg #(.WIDTH(5))DXlatchOpcode(.dataIn(sendOpcode), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(DX_Opcode));
    paramsingleReg #(.WIDTH(5))DXlatchALUop(.dataIn(sendALUop), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(DX_ALUop));
    paramsingleReg #(.WIDTH(5))DX_latchShiftAMT(.dataIn(sendShamt), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(DX_shamt));

    paramsingleReg #(.WIDTH(5))DX_RDeff(.dataIn(sendRDdec), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(RDeffex));
    paramsingleReg #(.WIDTH(5))DX_RS1eff(.dataIn(sendRS1dec), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(RS1effex));
    paramsingleReg #(.WIDTH(5))DX_RS2eff(.dataIn(sendRS2dec), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(RS2effex));
    
    // EXECUTE STAGE /////////////////////
    wire [31:0] ALUinA, ALUinB, ALUOutput, executePCplus1, DX_nextPCBranch, DX_nextPCJump, DX_ActualNextPC, multdivAns;
    wire [31:0] ALUinB_bypassCheck, ALUinB_base;
    wire DX_jtype, DX_branch, DX_bne, DX_blt;
    assign ALUinB_base = (DX_Opcode == 5'd5 || DX_Opcode == 5'd7 || DX_Opcode == 5'd8) ? DX_immed : DX_Bout;
    

    assign DX_branch = (DX_Opcode == 5'd2) || (DX_Opcode == 5'd6);
    wire DXisSetx, DXisBex;
    assign DXisSetx = DX_Opcode == 5'd21;
    assign DXisBex =  DX_Opcode == 5'd22;

    wire [4:0] ExActALUop;
    assign ExActALUop = (DX_branch || DXisBex) ? 5'd1 : DX_ALUop;

    wire isDiv, isMult, multDivReady;
    assign isDiv = (DX_ALUop == 5'd7) && (DX_Opcode == 5'b0);
    assign isMult = (DX_ALUop == 5'd6) && (DX_Opcode == 5'b0);
    
    //Bypassing: 
    //ALU A input MUX: either W data out, M data Out, or DX out

    assign ALUinA = ((RDeffmem == RS1effex && RS1effex != 5'b0) ? ((RDeffmem == 5'd30) ? XM_target : XM_ALUout) : ((RDeffwr == RS1effex && RS1effex != 5'b0) ? data_writeReg : DX_Aout));
    //fix the order: check if value in mem stage first, then writeback
    //assign ALUinA = ((RDeffwr == RS1effex && RS1effex != 5'b0) ? data_writeReg : ((RDeffmem == RS1effex && RS1effex != 5'b0) ? ((RDeffmem == 5'd30) ? XM_target : XM_ALUout) : DX_Aout));
    //ALU in B bypass MUX: either W data out, M data Out, or ALUinB (immed/from reg)

    assign ALUinB = ((DX_Opcode != 5'd7) && RDeffwr == RS2effex && RDeffwr != 5'b0) ? data_writeReg : (((DX_Opcode != 5'd7) && RDeffmem == RS2effex  && RDeffmem != 5'b0) ?  XM_ALUout : ALUinB_base);

    //control hazard jumps for jr
    wire isJ, isJr, isJAL;
    assign isJ = DX_Opcode == 5'd1;
    assign isJr = DX_Opcode == 5'd4;
    assign isJAL = DX_Opcode == 5'd3;
    wire [31:0] jrTargetVal = (RDeffwr == RS1effex && RS1effex != 5'b0) ? data_writeReg : ((RDeffmem == RS1effex  && RDeffmem != 5'b0) ? XM_ALUout : DX_Aout);

    assign DX_nextPCJump = isJr ? jrTargetVal : DX_target;

    //actual math stuff:
    wire aluOverflowFlag, multdivExceptionFlag;
    alu executeALU(.data_operandA(ALUinA), .data_operandB(ALUinB), .ctrl_ALUopcode(ExActALUop), .ctrl_shiftamt(DX_shamt), .data_result(ALUOutput), .isNotEqual(DX_bne), .isLessThan(DX_blt), .overflow(aluOverflowFlag));
    
    wire multPulse, divPulse;
    wire [7:0] mdcounter;
    nCount64 multdivTimer(.clk(clock), .reset(multDivReady && ((mdcounter == 8'd35 && isMult) || (mdcounter == 8'd67 && isDiv))), .wEn((isMult || isDiv) && ~multDivReady), .ans(mdcounter));

    
    assign multPulse = isMult && (mdcounter == 8'b0);
    assign divPulse = isDiv && (mdcounter == 8'b0);

    //multdiv_mine cpumultdiv(.data_operandA(ALUinA), .data_operandB(ALUinB), .ctrl_MULT(multPulse), .ctrl_DIV(divPulse), .clock(clock), .data_result(multdivAns), .data_exception(multdivExceptionFlag), .data_resultRDY(multDivReady));
    //multdiv cpumultdiv(.data_operandA(DX_Aout), .data_operandB(DX_Bout), .ctrl_MULT(multPulse), .ctrl_DIV(divPulse), .clock(clock), .data_result(multdivAns), .data_exception(), .data_resultRDY(multDivReady));

    assign doingMultDiv = (isMult || isDiv) && ~multDivReady;


    wire sendMultDivAns;
    assign sendMultDivAns = (isMult || isDiv) && multDivReady;

    wire [31:0] ALUmultDivAns;
    assign ALUmultDivAns = sendMultDivAns ? (multdivExceptionFlag ? (isMult ? 32'd4 : 32'd5) : multdivAns) : (aluOverflowFlag ? (DX_Opcode == 5'd5 ? 32'd2 : (DX_ALUop == 5'd0 ? 32'd1 : 32'd3)) : ALUOutput);

    wire exceptionThrown;
    assign exceptionThrown = multdivExceptionFlag || aluOverflowFlag;
    //update effective destination register: 

    wire [4:0] RDExceptionCheck = exceptionThrown ? 5'd30 : RDeffex;

    //branch checking logic: 

    assign DX_TrueBranch = ((DX_Opcode == 5'd2) && DX_bne) || ((DX_Opcode == 5'd6) && DX_blt) || (DXisBex && DX_bne);

    //branch bullshit addition stuff
    alu getPCplus1forBranch(.data_operandA(DXpc_out), .data_operandB(32'b1), .ctrl_ALUopcode(5'b0), .ctrl_shiftamt(), .data_result(executePCplus1), .isNotEqual(), .isLessThan(), .overflow());
    alu branchCalc(.data_operandA(executePCplus1), .data_operandB(DX_immed), .ctrl_ALUopcode(5'b0), .ctrl_shiftamt(), .data_result(DX_nextPCBranch), .isNotEqual(), .isLessThan(), .overflow());

    //give jump or branch address and send back
    
    assign DX_ActualNextPC = DX_branch ? DX_nextPCBranch : DX_nextPCJump;
    assign branchorJumpPC = DX_ActualNextPC;
    assign branchorJump = DX_TrueBranch || (DX_Opcode == 5'd1) || (DX_Opcode == 5'd3) || (DX_Opcode == 5'd4);
    assign jumpTaken = (DX_Opcode == 5'd1) || (DX_Opcode == 5'd3) || (DX_Opcode == 5'd4);


    wire [31:0] DXsetXval;
    assign DXsetXval = DX_target;

    ////Memory implementation
        /* X/M: must latch 
        - address_imem (PC)
        - q_imem (instruction)
        - ctrl_readRegA
        - ctrl_readRegB
        - "ALU output"
        */    
    wire [31:0] XM_ALUout, XM_dataB, XMinsn, XM_target, XM_setXval;
    wire XMexception;
    wire [4:0] RDeffmem, RS1effmem, RS2effmem;
    singleReg XMlatchInsn(.dataIn(DXinsn_out), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(XMinsn));
    singleReg XMALUoutput(.dataIn(ALUmultDivAns), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(XM_ALUout));
    singleReg XMdataB(.dataIn(DX_Bout), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(XM_dataB));
    singleReg XMlatchTarget(.dataIn(executePCplus1), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(XM_target));
    singleReg XMlatchSetXval(.dataIn(DXsetXval), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(XM_setXval));

    paramsingleReg #(.WIDTH(1))XMlatchException(.dataIn(exceptionThrown), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(XMexception));

    paramsingleReg #(.WIDTH(5))XM_RDeff(.dataIn(RDExceptionCheck), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(RDeffmem));
    paramsingleReg #(.WIDTH(5))XM_RS1eff(.dataIn(RS1effex), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(RS1effmem));
    paramsingleReg #(.WIDTH(5))XM_RS2eff(.dataIn(RS2effex), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(RS2effmem));

    // MEMORY STAGE /////////////////
        //DO LATER
        /* 	output [31:0] address_dmem, data;
	    output wren;
	    input [31:0] q_dmem;
        */
        //for sw insn
        assign wren = (XMinsn[31:27] == 5'd7);
        
        //bypassing for data
        assign data = (RS2effmem == RDeffwr && (RDeffwr != 5'b0)) ? data_writeReg : XM_dataB;
        assign address_dmem = XM_ALUout;
        
        wire [31:0] dmemData;
        assign dmemData = q_dmem;

    /* M/W: must latch 
        - address_imem (PC)
        - q_imem (instruction)
        - ctrl_readRegA
        - ctrl_readRegB
        - "ALU output"
        - "data memory out" 
    */
    wire [31:0] MW_ALUout, MWinsn, MW_target, MW_setXval, MWdmemData;
    wire MWexception;
    wire [4:0] RDeffwr, RS1effwr, RS2effwr;
    singleReg MWinsnLatch(.dataIn(XMinsn), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(MWinsn));
    singleReg MWaluoutLatch(.dataIn(XM_ALUout), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(MW_ALUout));
    singleReg MWlatchTarget(.dataIn(XM_target), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(MW_target));
    singleReg MWlatchSetXval(.dataIn(XM_setXval), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(MW_setXval));
    singleReg MWlatchdmemVal(.dataIn(dmemData), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(MWdmemData));

    paramsingleReg #(.WIDTH(1))MWlatchException(.dataIn(XMexception), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(MWexception));

    paramsingleReg #(.WIDTH(5))MW_RDeff(.dataIn(RDeffmem), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(RDeffwr));
    paramsingleReg #(.WIDTH(5))MW_RS1eff(.dataIn(RS1effmem), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(RS1effwr));
    paramsingleReg #(.WIDTH(5))MW_RS2eff(.dataIn(RS2effmem), .wEnable(~doingMultDiv), .clk(~clock), .reset(reset), .dataOut(RS2effwr));

    // WRITEBACK STAGE ////////////////////////////////////
    wire[4:0] MWOpcode;
    assign MWOpcode = MWinsn[31:27];
    wire normalDestReg;
    assign normalDestReg = (MWOpcode == 5'd0) || (MWOpcode == 5'd5) || (MWOpcode == 5'd8);
    assign destWriteReg = MWexception ? 5'd30 : ((normalDestReg) ? MWinsn[26:22] : ((MWOpcode == 5'd3) ? 5'd31 : ((MWOpcode == 5'd21) ? 5'd30 : 5'b0)));
    assign data_writeReg = (MWOpcode == 5'd3) ? MW_target : ((MWOpcode == 5'd21) ? MW_setXval : ((MWOpcode == 5'd8) ? MWdmemData : MW_ALUout));

    assign ALUoutputValid = (MWOpcode == 5'd0) || (MWOpcode == 5'd5);
    assign WritebackRegEnable = (MWOpcode == 5'd0) || (MWOpcode == 5'd5) || (MWOpcode == 5'd8) || (MWOpcode == 5'd21) || (MWOpcode == 5'd3);
	/* END CODE */

endmodule
