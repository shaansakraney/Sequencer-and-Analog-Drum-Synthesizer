module regfile (
	clock,
	ctrl_writeEnable, ctrl_reset, ctrl_writeReg,
	ctrl_readRegA, ctrl_readRegB, data_writeReg,
	data_readRegA, data_readRegB,
	inSwitches, inbtns, outLeds, playin, layersOut, currLayer, layer1data, layer2data
);

	input clock, ctrl_writeEnable, ctrl_reset;
	input [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB;
	input [31:0] data_writeReg;
	wire [31:0] dataToWrite;
	output currLayer;
    output [7:0] layer1data, layer2data;
    
	//I/O stuff: (all are 0 padded above)
		//BTN order: {BTNU, BTND, BTNC, BTNL, BTNR};
	wire[31:0] BTNU32, BTND32, BTNC32, BTNL32, BTNR32;
	assign BTNR32 = {31'b0, inbtns[0]};
	assign BTNL32 = {31'b0, inbtns[1]};
	//LR not needed right now 
	assign BTNC32 = {31'b0, inbtns[2]};
    assign BTND32 = {31'b0, inbtns[3]};
	assign BTNU32 = {31'b0, inbtns[4]};
	
		//switches are from left to right (1st click is bit 7, last click is bit 0)
		
	input [31:0] inSwitches, inbtns;
	output [31:0] outLeds, layersOut;
    
    input playin;
    wire [31:0] playin32;
    assign playin32 = {31'b0, playin};
    
	wire [31:0] BTNUreg, BTNDreg, BTNCreg, BTNLreg, BTNRreg;
	//assign 
	
	assign dataToWrite = (ctrl_writeReg == 5'd10) ? inSwitches : data_writeReg;

	output [31:0] data_readRegA, data_readRegB;

	// add your code here


	//decoder for which register to write enable
	wire [31:0] WregEn;
	dec5to32 writeDecoder(.sel(ctrl_writeReg), .enable(ctrl_writeEnable), .out(WregEn));

	//output wires to MUXs
	wire [31:0] regOut [31:0];

	//actual regs (excluding 0: from generate loop)



	//Actual registers
	zeroReg reg0(.dataOut(regOut[0]));
	singleReg reg1(.dataIn(dataToWrite), .wEnable(WregEn[1]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[1]));
	singleReg reg2(.dataIn(dataToWrite), .wEnable(WregEn[2]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[2]));
	singleReg reg3(.dataIn(dataToWrite), .wEnable(WregEn[3]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[3]));
	singleReg reg4(.dataIn(dataToWrite), .wEnable(WregEn[4]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[4]));
	singleReg reg5(.dataIn(dataToWrite), .wEnable(WregEn[5]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[5]));
	singleReg reg6(.dataIn(dataToWrite), .wEnable(WregEn[6]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[6]));
	singleReg reg7(.dataIn(dataToWrite), .wEnable(WregEn[7]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[7]));
	singleReg reg8(.dataIn(dataToWrite), .wEnable(WregEn[8]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[8]));
	singleReg reg9(.dataIn(dataToWrite), .wEnable(WregEn[9]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[9]));

	//reg 10 is for switches
	singleReg reg10(.dataIn(inSwitches), .wEnable(1'b1), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[10]));
    //reg 11 BTNU, reg 12 BTND, reg 13 BTNC
	singleReg reg11(.dataIn(BTNU32), .wEnable(1'b1), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[11]));
	singleReg reg12(.dataIn(BTND32), .wEnable(1'b1), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[12]));
	singleReg reg13(.dataIn(BTNC32), .wEnable(1'b1), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[13]));
	
	//playswitch;
	singleReg reg14(.dataIn(playin32), .wEnable(1'b1), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[14]));
	
	singleReg reg15(.dataIn(dataToWrite), .wEnable(WregEn[15]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[15]));
	singleReg reg16(.dataIn(dataToWrite), .wEnable(WregEn[16]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[16]));
	singleReg reg17(.dataIn(dataToWrite), .wEnable(WregEn[17]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[17]));
	singleReg reg18(.dataIn(dataToWrite), .wEnable(WregEn[18]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[18]));
	singleReg reg19(.dataIn(dataToWrite), .wEnable(WregEn[19]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[19]));

	singleReg reg20(.dataIn(dataToWrite), .wEnable(WregEn[20]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[20]));
	singleReg reg21(.dataIn(dataToWrite), .wEnable(WregEn[21]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[21]));
	singleReg reg22(.dataIn(dataToWrite), .wEnable(WregEn[22]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[22]));
	singleReg reg23(.dataIn(dataToWrite), .wEnable(WregEn[23]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[23]));
	singleReg reg24(.dataIn(dataToWrite), .wEnable(WregEn[24]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[24]));
	singleReg reg25(.dataIn(dataToWrite), .wEnable(WregEn[25]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[25]));
	singleReg reg26(.dataIn(dataToWrite), .wEnable(WregEn[26]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[26]));
	singleReg reg27(.dataIn(dataToWrite), .wEnable(WregEn[27]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[27]));
	singleReg reg28(.dataIn(dataToWrite), .wEnable(WregEn[28]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[28]));
	//output 
	singleReg reg29(.dataIn(dataToWrite), .wEnable(WregEn[29]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[29]));

	singleReg reg30(.dataIn(dataToWrite), .wEnable(WregEn[30]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[30]));
	singleReg reg31(.dataIn(dataToWrite), .wEnable(WregEn[31]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[31]));

	//read decoders:
	wire [31:0] AregEn, BregEn;
	dec5to32 readAdecoder(.sel(ctrl_readRegA), .enable(1'b1), .out(AregEn));
	dec5to32 readBdecoder(.sel(ctrl_readRegB), .enable(1'b1), .out(BregEn));
	
	wire [31:0] AreadVal, BreadVal;
	genvar i;
    generate 
        for (i = 0; i < 32; i = i+1) begin : genTriStates
            //assign bus = enable ? data[7:0] : 8'bz;
			assign AreadVal = AregEn[i] ? regOut[i] : 32'bz;
			assign BreadVal = BregEn[i] ? regOut[i] : 32'bz;
        end
    endgenerate

	assign data_readRegA = AreadVal;
	assign data_readRegB = BreadVal;
    
    //right hand lights:
    wire [7:0] tickOneHot;
    assign tickOneHot[7] = (playin == 1'b1) ? ((regOut[6] == 3'd0) ? 1'b1 : 1'b0) : 1'b0;
    assign tickOneHot[6] = (playin == 1'b1) ? ((regOut[6] == 3'd1) ? 1'b1 : 1'b0) : 1'b0;
    assign tickOneHot[5] = (playin == 1'b1) ? ((regOut[6] == 3'd2) ? 1'b1 : 1'b0) : 1'b0;
    assign tickOneHot[4] = (playin == 1'b1) ? ((regOut[6] == 3'd3) ? 1'b1 : 1'b0) : 1'b0;
    assign tickOneHot[3] = (playin == 1'b1) ? ((regOut[6] == 3'd4) ? 1'b1 : 1'b0) : 1'b0;
    assign tickOneHot[2] = (playin == 1'b1) ? ((regOut[6] == 3'd5) ? 1'b1 : 1'b0) : 1'b0;
    assign tickOneHot[1] = (playin == 1'b1) ? ((regOut[6] == 3'd6) ? 1'b1 : 1'b0) : 1'b0;
    assign tickOneHot[0] = (playin == 1'b1) ? ((regOut[6] == 3'd7) ? 1'b1 : 1'b0) : 1'b0;
    
	//output assignments:
	assign outLeds = {16'b0, tickOneHot, regOut[10][0], regOut[10][1], regOut[10][2], regOut[10][3], regOut[10][4], regOut[10][5], regOut[10][6], regOut[10][7]};
	//use regOut[9] to 7 segment display
	assign layersOut = regOut[29];
	assign currLayer = regOut[9][1];
	//assign currLayer = regOut[10][0];
	assign layer1data = regOut[1][7:0];
	assign layer2data = regOut[2][7:0];
	

endmodule
