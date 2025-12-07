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

module Wrapper (clock, reset,
				SW, 
				LED,
				BTNU, BTND, BTNC, BTNL, BTNR, LED16_B, LED16_G, LED16_R, 
				layer0, layer1
				);
	input clock, reset;
	//input: switches and buttons

	//STILL NEED TO ADD JA Pins for output
	input [15:0] SW;
	output [15:0] LED;
	input BTNU, BTND, BTNC, BTNL, BTNR;
	output LED16_B, LED16_G, LED16_R, layer0, layer1;
	wire [7:0] switches, LEDs;
	wire [4:0] btns;
	wire [2:0] LEDrgb;

	assign switches = {SW[15:8]};
	//assign LEDS = {LED[15:8]};
	assign btns = {BTNU, BTND, BTNC, BTNL, BTNR};
	//assign LEDrgb = {LED16_R, LED16_G, LED16_B};
	assign LED16_B = LEDrgb[0];
	assign LED16_G = LEDrgb[1];
	assign LED16_R = LEDrgb[2];
	
	

	//normalize to 32 bits for regfile in/out;
	wire [31:0] Switches32, Leds32, btns32, rgb32;
	assign Switches32 = {24'b0, switches};
	assign LED = {Leds32[7:0], Leds32[15:8]};
	assign btns32 = {27'b0, btns};
	assign rgb32 = {29'b0, LEDrgb};
	assign layersOut32 = {30'b0, layer1, layer0};
	

	wire rwe, mwe;
	wire[4:0] rd, rs1, rs2;
	wire[31:0] instAddr, instData, 
		rData, regA, regB,
		memAddr, memDataIn, memDataOut;


	// ADD YOUR MEMORY FILE HERE
	localparam INSTR_FILE = "";
	
	// Main Processing Unit
	processor CPU(.clock(clock), .reset(reset), 
								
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
	InstMem(.clk(clock), 
		.addr(instAddr[11:0]), 
		.dataOut(instData));
	
	// Register File
	regfile RegisterFile(.clock(clock), 
		.ctrl_writeEnable(rwe), .ctrl_reset(reset), 
		.ctrl_writeReg(rd),
		.ctrl_readRegA(rs1), .ctrl_readRegB(rs2), 
		.data_writeReg(rData), .data_readRegA(regA), .data_readRegB(regB),
		.inSwitches(Switches32), .inbtns(btns32), .outLeds(Leds32), .outRGB(rgb32));
		
	// Processor Memory (RAM)
	RAM ProcMem(.clk(clock), 
		.wEn(mwe), 
		.addr(memAddr[11:0]), 
		.dataIn(memDataIn), 
		.dataOut(memDataOut));


endmodule
