module alu(data_operandA, data_operandB, ctrl_ALUopcode, ctrl_shiftamt, data_result, isNotEqual, isLessThan, overflow);

    input [31:0] data_operandA, data_operandB;
    input [4:0] ctrl_ALUopcode, ctrl_shiftamt;

    output [31:0] data_result;
    output isNotEqual, isLessThan, overflow;

    // add your code here

    //add mux to figure out what goes where

    //adder sub block
    //Should perform addition and subtraction, also will return overflow, isnotequal, and islessthan
    wire[31:0] adderAns;
    fullAdder myAdder(.data_operandA(data_operandA), .data_operandB(data_operandB), .ctrl_ALUopcode(ctrl_ALUopcode), .ans(adderAns), .overflow(overflow), .isNotEqual(isNotEqual), .isLessThan(isLessThan));

    //shifter
    wire[31:0] shifterAns;
    wire isShiftRightLogicOr, chooseWithinModule;
    assign isShiftRightLogicOr = ctrl_ALUopcode[1];
    assign chooseWithinModule = ctrl_ALUopcode[0];
    //shiftAmt, shiftRight, data, ans
    shifter myShifter(.shiftAmt(ctrl_shiftamt), .shiftRight(chooseWithinModule), .data(data_operandA), .ans(shifterAns));

    //logic
    wire[31:0] logicAns;
    //dataA, dataB, isOr, ans
    logicCalc myLogic(.dataA(data_operandA), .dataB(data_operandB), .isOr(chooseWithinModule), .ans(logicAns));

    //logic to choose which output to send
    //look at bits [2:1] of Opcode
    //00->AdderAns; 01->logicAns; 10->shifterAns;
    wire [31:0] adderOrLogic;
    wire [1:0] outSelect;
    assign outSelect = {ctrl_ALUopcode[2], isShiftRightLogicOr};
    assign adderOrLogic = outSelect[0] ? logicAns : adderAns;
    assign data_result = outSelect[1] ? shifterAns : adderOrLogic;
    
endmodule