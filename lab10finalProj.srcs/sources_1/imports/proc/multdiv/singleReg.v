module singleReg(dataIn, wEnable, clk, reset, dataOut);
    input wEnable, reset, clk;
    input [31:0] dataIn;

    output [31:0] dataOut;

    genvar i;
    generate 
        for (i = 0; i < 32; i = i+1) begin : genDFFs
            dffe_ref dffe(.q(dataOut[i]), .d(dataIn[i]), .clk(clk), .en(wEnable), .clr(reset));
        end
    endgenerate

endmodule