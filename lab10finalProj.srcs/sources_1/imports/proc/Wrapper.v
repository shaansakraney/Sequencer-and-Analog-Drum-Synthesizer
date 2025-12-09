`timescale 1ns / 1ps
/**
 * 
 * READ THIS DESCRIPTION:
 *
 * This is the Wrapper module that will serve as the header file combining your processor, 
 * RegFile and Memory elements together.
 *
 * This file will be used to generate the bitstream to upload to the FPGA.
 * We have provided a sibling file, Wrapper_tb.v so that you can test your processor's functionality.
 * 
 * We will be using our own separate Wrapper_tb.v to test your code. You are allowed to make changes to the Wrapper files 
 * for your own individual testing, but we expect your final processor.v and memory modules to work with the 
 * provided Wrapper interface.
 * 
 * Refer to Lab 5 documents for detailed instructions on how to interface 
 * with the memory elements. Each imem and dmem modules will take 12-bit 
 * addresses and will allow for storing of 32-bit values at each address. 
 * Each memory module should receive a single clock. At which edges, is 
 * purely a design choice (and thereby up to you). 
 * 
 * You must change line 36 to add the memory file of the test you created using the assembler
 * For example, you would add sample inside of the quotes on line 38 after assembling sample.s
 *
 **/

module Wrapper (clock,
				SW, 
				LED, LED16_B, LED16_G, LED16_R,
				BTNU, BTND, BTNC, BTNL, BTNR,  
				layer0, layer1,
				CA, CB, CC, CD, CE, CF, CG, AN, //7 segment display
				hSync, vSync, VGA_R, VGA_G,  VGA_B,  //VGA
                );
	input clock;
	//input: switches and buttons
	wire reset;
	assign reset = 1'b0;
    
    //make 50MHz clock
    wire clk50, locked1, locked2;
    
    
	// Using PLL to make a 50 MHz clock

    
    clk_wiz_1 pll50(
        .clk_out1(clk50), 	// 50 MHz output clock
		.reset(reset),
		.locked(locked2), 
		.clk_in1(clock)); 	// 100 MHz system clock input

	//VGA outputs:
	output hSync; 		// H Sync Signal
	output vSync; 		// Vertical Sync Signal
	output[3:0] VGA_R;  // Red Signal Bits
	output[3:0] VGA_G;  // Green Signal Bits
	output[3:0] VGA_B;  // Blue Signal Bits
	
	
	input [15:0] SW;
	output [15:0] LED;
	input BTNU, BTND, BTNC, BTNL, BTNR;
	output LED16_B, LED16_G, LED16_R, layer0, layer1;
	wire [7:0] switches, LEDs;
	wire [4:0] btns;
	wire [2:0] LEDrgb;
	wire play;
	wire currLayer;
    
    //layer switches
	assign switches = {SW[8], SW[9], SW[10], SW[11], SW[12], SW[13], SW[14], SW[15]};
	//play I/O
	assign play = SW[0];
	assign LEDrgb[0] = 1'b0;
	assign LEDrgb[1] = play ? 1'b1 : 1'b0;
	assign LEDrgb[2] = play ? 1'b0 : 1'b1;
	assign btns = {BTNU, BTND, BTNC, BTNL, BTNR};
	assign LED16_B = LEDrgb[0];
	assign LED16_G = LEDrgb[1];
	assign LED16_R = LEDrgb[2];
	
	//7 seg display: 
	output CA, CB, CC, CD, CE, CF, CG;
    output[7:0] AN;
    assign AN[7:1] = 7'b1111111;
    assign AN[0] = 1'b0;
    
    wire onOne, onTwo;
    assign CA = onTwo;
    assign CB = 1'b0;
    assign CC = onOne;
    assign CD = onTwo;
    assign CE = onTwo;
    assign CF = 1'b1;
    assign CG = onTwo;
    
    assign onOne = currLayer ? 1'b1 : 1'b0;
    assign onTwo = currLayer ? 1'b0 : 1'b1;
    
    
	//normalize to 32 bits for regfile in/out;
	wire [31:0] Switches32, Leds32, btns32, rgb32, layersOut32;
	assign Switches32 = {24'b0, switches};
	assign LED = {Leds32[7:0], Leds32[15:8]};
	assign btns32 = {27'b0, btns};
	//assign layersOut32 = {30'b0, layer1, layer0};
	assign layer1 = layersOut32[1];
	assign layer0 = layersOut32[0];
	wire [7:0] L1Data, L2Data;

	wire rwe, mwe;
	wire[4:0] rd, rs1, rs2;
	wire[31:0] instAddr, instData, 
		rData, regA, regB,
		memAddr, memDataIn, memDataOut;


	// ADD YOUR MEMORY FILE HERE
	localparam INSTR_FILE = "drumsequencer";
	
	// Main Processing Unit
	processor CPU(.clock(clk50), .reset(reset), 
								
		// ROM
		.address_imem(instAddr), .q_imem(instData),
									
		// Regfile
		.ctrl_writeEnable(rwe),     .ctrl_writeReg(rd),
		.ctrl_readRegA(rs1),     .ctrl_readRegB(rs2), 
		.data_writeReg(rData), .data_readRegA(regA), .data_readRegB(regB),
									
		// RAM
		.wren(mwe), .address_dmem(memAddr), 
		.data(memDataIn), .q_dmem(memDataOut)); 
	
	// Instruction Memory (ROM)
	ROM #(.MEMFILE({INSTR_FILE, ".mem"}))
	InstMem(.clk(clk50), 
		.addr(instAddr[11:0]), 
		.dataOut(instData));
	
	// Register File
	regfile RegisterFile(.clock(clk50), 
		.ctrl_writeEnable(rwe), .ctrl_reset(reset), 
		.ctrl_writeReg(rd),
		.ctrl_readRegA(rs1), .ctrl_readRegB(rs2), 
		.data_writeReg(rData), .data_readRegA(regA), .data_readRegB(regB),
		.inSwitches(Switches32), .inbtns(btns32), .outLeds(Leds32), .playin(play), .layersOut(layersOut32), .currLayer(currLayer), .layer1data(L1Data), .layer2data(L2Data));
		
	// Processor Memory (RAM)`
	RAM ProcMem(.clk(clk50), 
		.wEn(mwe), 
		.addr(memAddr[11:0]), 
		.dataIn(memDataIn), 
		.dataOut(memDataOut));
	
	VGAController myVga(.clk(clock), .reset(1'b0), .hSync(hSync), .vSync(vSync), .VGA_R(VGA_R), .VGA_G(VGA_G), .VGA_B(VGA_B), 
	.L1data(L1Data), .L2data(L2Data), .Timedata(Leds32[15:8]), .currLayer(currLayer), .isPlay(play)); 

endmodule
