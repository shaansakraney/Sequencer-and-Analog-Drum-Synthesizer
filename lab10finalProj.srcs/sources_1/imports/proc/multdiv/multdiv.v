module multdiv(
	data_operandA, data_operandB, 
	ctrl_MULT, ctrl_DIV, 
	clock, 
	data_result, data_exception, data_resultRDY);

    input [31:0] data_operandA, data_operandB;
    input ctrl_MULT, ctrl_DIV, clock;

    output [31:0] data_result;
    output data_exception, data_resultRDY;

    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////

    //MUX LOGIC FOR CHOOSING OUTPUT: 
    wire isDiv, isDivRegEn;
    or logGate1(isDivRegEn, ctrl_MULT, ctrl_DIV); //write enable isDiv every time there is a new mult or divide instruction
    dffe_ref DivOrMult(.q(isDiv), .d(ctrl_DIV), .clk(clock), .en(isDivRegEn), .clr(1'b0)); //never should need to clear
    
    wire multReady, divReady;

    ////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    //MULTIPLICATION STUFF BELOW: 

    //control output wires
    wire adding;
    wire addzero, subStep, shiftM, shiftR;
    //for bonus bit
    wire Cout32;
    //counter 
    wire[5:0] mCount;
    assign shiftR = ~ctrl_MULT & ~mCount[5] & mCount[0];

    wire [31:0] multiplier;
    assign multiplier = data_operandB;

    wire [32:0] multiplicandOG;
    wire [32:0] multiplicandShift;

    //multiplicand register
    wire [32:0] multshiftorno, multforAdder;
    singleReg multiplicandReg(.dataIn(data_operandA), .wEnable(ctrl_MULT), .clk(clock), .dataOut(multiplicandOG[31:0]));
    assign multiplicandShift = multiplicandOG << 1;
    assign multiplicandOG[32] = multiplicandOG[31];
    assign multshiftorno = shiftM ? multiplicandShift : multiplicandOG;
    assign multforAdder = addzero ? 33'b0 : multshiftorno;
    
    wire signbitlogic;
    xor sblog(signbitlogic, multforAdder[32], subStep);


    //create shift register and connect bottom to data B
    wire [31:0] midMultAns, midMultHis;
    wire [2:0] analysisBits;
    assign analysisBits[2:1] = midMultAns[1:0];
    wire rst; //reset
    wire currBonusBit, nextBonusBit;
    assign rst = 1'b0;
    assign nextBonusBit = ctrl_MULT ? 1'b0 : adding ? ((Cout32 ^ signbitlogic) ^ currBonusBit) : currBonusBit;

    wire [31:0] adderAns; 

    shiftReg prodandMultiplier(.dataInLo(multiplier), .dataInHi(adderAns), .load(ctrl_MULT), .wEnable(1'b1), .shifting(shiftR), .adding(adding), .clk(clock), .reset(rst), .dataOutLo(midMultAns), .dataOutHi(midMultHis), .currSignBit(currBonusBit), .currSidecar(analysisBits[0]));
    dffe_ref bonusBit(.q(currBonusBit), .d(nextBonusBit), .clk(clock), .en(1'b1), .clr(rst));

    //adder notes (for when shift reg works) overflow gives Cout32, sub = 1 = true

    fullAdderM adder(.data_operandA(midMultHis), .data_operandB(multforAdder[31:0]), .sub(subStep), .ans(adderAns), .isNotEqual(), .isLessThan(), .MSBout(Cout32));
        //sign bit calculation add here:
    

    //control logic

    mControl multControl(.clk(clock), .qbus(analysisBits), .count(mCount), .add(adding), .sub(subStep), .shift(shiftM), .ready(multReady));
    assign addzero = ~adding;
    
    //counter
    //CHANGE!!!! Shouldn't be ctrl_mult, should be something from the ctrl logic
    counter32 multCount(.clk(clock), .reset(ctrl_MULT), .ans(mCount));



    ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
    //DIVISION STARTS HERE: 
    wire dShifting, dSub, dAdding;
    wire q0update;
    wire [6:0] dCount;
    counter64 divCounter(.clk(clock), .reset(ctrl_DIV), .ans(dCount));
    //check this logic i think (might need to add 1 more step)
    wire DshiftR, DCout32;
    assign DshiftR = ~ctrl_DIV & ~dCount[0];

    //divisor:
    wire [31:0] divisorLatch, DAdderAns;
    
    //Save if inputs are negative
    wire DansIsNeg, DinputSigns;
    assign DinputSigns = data_operandA[31] ^ data_operandB[31];
    dffe_ref anssignHolder(.q(DansIsNeg), .d(DinputSigns), .clk(clock), .en(ctrl_DIV), .clr(rst)); 

    //normalize divisor sign
    wire [31:0] dataInDivisor, flippedDivisor, NegDivisor;
    assign flippedDivisor = ~data_operandB;
    fullAdderM divisorFlipper(.data_operandA(flippedDivisor), .data_operandB(32'b1), .sub(1'b0), .ans(NegDivisor), .isNotEqual(), .isLessThan(), .MSBout());
    assign dataInDivisor = data_operandB[31] ? NegDivisor : data_operandB;

    singleReg divisorReg(.dataIn(dataInDivisor), .wEnable(ctrl_DIV), .clk(clock), .dataOut(divisorLatch));
    
    //adder and shift reg
    //normalize dividend sign
    wire [31:0] dividend, flippedDividend, negDividend;
    assign flippedDividend = ~data_operandA;
    fullAdderM dividendnegator(.data_operandA(flippedDividend), .data_operandB(32'b1), .sub(1'b0), .ans(negDividend), .isNotEqual(), .isLessThan(), .MSBout());

    assign dividend = data_operandA[31] ? negDividend : data_operandA;

    //FINISH IMPELEMENTING SIGN BIT;
    wire [31:0] midDivAns, midDivHis;
    wire DSignBitLogic;
    wire divisorSign;
    wire RsignCurr, RsignNext;
    assign divisorSign = divisorLatch[31];
    xor Dsblog(DSignBitLogic, divisorSign, dSub);

    // replace this block once internal shift reg is ready.
    //redoing this line because it's broken
    //assign RsignNext = ctrl_DIV ? 1'b0 : dAdding ? ((DCout32 ^ DSignBitLogic) ^ RsignCurr) : RsignCurr;
    assign RsignNext = ctrl_DIV ? 1'b0 : dAdding ? (dSub ? (RsignCurr & ~divisorSign) | (~(RsignCurr ^ divisorSign) & DCout32) : (RsignCurr & divisorSign) | ((RsignCurr | divisorSign) & DCout32)) : RsignCurr;

    //dffe_ref remainderSign(.q(RsignCurr), .d(RsignNext), .clk(clock), .en(1'b1), .clr(rst)); //this line will prolly end up being redundant I think
    
    dControl divController(.clk(clock), .Rmsb(midDivHis[31]), .count(dCount), .add(dAdding), .sub(dSub), .ready(divReady), .newQ0(q0update));

    shiftRegD remainderandquotient(.dataInLo(dividend), .dataInHi(DAdderAns), .load(ctrl_DIV), .wEnable(1'b1), .shifting(DshiftR), .adding(dAdding), .clk(clock), .reset(1'b0), .dataOutLo(midDivAns), .dataOutHi(midDivHis), .RsignNext(RsignNext), .RsignCurr(RsignCurr),.newQ0(q0update));

    fullAdderM divAdder(.data_operandA(midDivHis), .data_operandB(divisorLatch), .sub(dSub), .ans(DAdderAns), .isNotEqual(), .isLessThan(), .MSBout(DCout32));

    //FINAL OUTPUT LOGIC: 
    wire divby0; 

    //calculating neg answer in case
    wire [31:0] DivAnsFlipped, DivNegAns;
    assign DivAnsFlipped = ~midDivAns;

    fullAdderM divAnsFlipper(.data_operandA(DivAnsFlipped), .data_operandB(32'b1), .sub(1'b0), .ans(DivNegAns), .isNotEqual(), .isLessThan(), .MSBout());

    assign divby0 = ~(|divisorLatch);
    assign data_result = isDiv ? (divby0 ? 32'b0 : (DansIsNeg ? DivNegAns : midDivAns)) : midMultAns;
    assign data_exception = isDiv ? (divby0) : (mCount[5] ? |({currBonusBit, midMultHis[31:0]} ^ {33{midMultAns[31]}}) : 1'b0);
    assign data_resultRDY = isDiv ? (divby0 ? 1'b1 : divReady) : multReady;
endmodule