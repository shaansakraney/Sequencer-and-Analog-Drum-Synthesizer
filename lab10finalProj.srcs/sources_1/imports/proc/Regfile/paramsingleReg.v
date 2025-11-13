module paramsingleReg#(parameter WIDTH = 32) (dataIn, wEnable, clk, reset, dataOut);
    input wEnable, reset, clk;
    input [WIDTH-1:0] dataIn;

    output [WIDTH-1:0] dataOut;

    genvar i;
    generate 
        for (i = 0; i < WIDTH; i = i+1) begin : genDFFs
            dffe_ref dffe(.q(dataOut[i]), .d(dataIn[i]), .clk(clk), .en(wEnable), .clr(reset));
        end
    endgenerate
endmodule