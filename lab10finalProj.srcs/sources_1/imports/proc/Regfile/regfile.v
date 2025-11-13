module regfile (
	clock,
	ctrl_writeEnable, ctrl_reset, ctrl_writeReg,
	ctrl_readRegA, ctrl_readRegB, data_writeReg,
	data_readRegA, data_readRegB
);

	input clock, ctrl_writeEnable, ctrl_reset;
	input [4:0] ctrl_writeReg, ctrl_readRegA, ctrl_readRegB;
	input [31:0] data_writeReg;

	output [31:0] data_readRegA, data_readRegB;

	// add your code here


	//decoder for which register to write enable
	wire [31:0] WregEn;
	dec5to32 writeDecoder(.sel(ctrl_writeReg), .enable(ctrl_writeEnable), .out(WregEn));

	//output wires to MUXs
	wire [31:0] regOut [31:0];

	//Actual registers
	zeroReg reg0(.dataOut(regOut[0]));
	singleReg reg1(.dataIn(data_writeReg), .wEnable(WregEn[1]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[1]));
	singleReg reg2(.dataIn(data_writeReg), .wEnable(WregEn[2]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[2]));
	singleReg reg3(.dataIn(data_writeReg), .wEnable(WregEn[3]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[3]));
	singleReg reg4(.dataIn(data_writeReg), .wEnable(WregEn[4]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[4]));
	singleReg reg5(.dataIn(data_writeReg), .wEnable(WregEn[5]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[5]));
	singleReg reg6(.dataIn(data_writeReg), .wEnable(WregEn[6]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[6]));
	singleReg reg7(.dataIn(data_writeReg), .wEnable(WregEn[7]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[7]));
	singleReg reg8(.dataIn(data_writeReg), .wEnable(WregEn[8]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[8]));
	singleReg reg9(.dataIn(data_writeReg), .wEnable(WregEn[9]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[9]));

	singleReg reg10(.dataIn(data_writeReg), .wEnable(WregEn[10]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[10]));
	singleReg reg11(.dataIn(data_writeReg), .wEnable(WregEn[11]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[11]));
	singleReg reg12(.dataIn(data_writeReg), .wEnable(WregEn[12]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[12]));
	singleReg reg13(.dataIn(data_writeReg), .wEnable(WregEn[13]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[13]));
	singleReg reg14(.dataIn(data_writeReg), .wEnable(WregEn[14]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[14]));
	singleReg reg15(.dataIn(data_writeReg), .wEnable(WregEn[15]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[15]));
	singleReg reg16(.dataIn(data_writeReg), .wEnable(WregEn[16]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[16]));
	singleReg reg17(.dataIn(data_writeReg), .wEnable(WregEn[17]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[17]));
	singleReg reg18(.dataIn(data_writeReg), .wEnable(WregEn[18]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[18]));
	singleReg reg19(.dataIn(data_writeReg), .wEnable(WregEn[19]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[19]));

	singleReg reg20(.dataIn(data_writeReg), .wEnable(WregEn[20]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[20]));
	singleReg reg21(.dataIn(data_writeReg), .wEnable(WregEn[21]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[21]));
	singleReg reg22(.dataIn(data_writeReg), .wEnable(WregEn[22]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[22]));
	singleReg reg23(.dataIn(data_writeReg), .wEnable(WregEn[23]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[23]));
	singleReg reg24(.dataIn(data_writeReg), .wEnable(WregEn[24]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[24]));
	singleReg reg25(.dataIn(data_writeReg), .wEnable(WregEn[25]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[25]));
	singleReg reg26(.dataIn(data_writeReg), .wEnable(WregEn[26]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[26]));
	singleReg reg27(.dataIn(data_writeReg), .wEnable(WregEn[27]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[27]));
	singleReg reg28(.dataIn(data_writeReg), .wEnable(WregEn[28]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[28]));
	singleReg reg29(.dataIn(data_writeReg), .wEnable(WregEn[29]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[29]));

	singleReg reg30(.dataIn(data_writeReg), .wEnable(WregEn[30]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[30]));
	singleReg reg31(.dataIn(data_writeReg), .wEnable(WregEn[31]), .clk(clock), .reset(ctrl_reset), .dataOut(regOut[31]));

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


endmodule
