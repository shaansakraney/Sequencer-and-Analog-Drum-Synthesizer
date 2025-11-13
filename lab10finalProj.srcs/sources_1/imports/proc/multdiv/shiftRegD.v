module shiftRegD(dataInLo, dataInHi, load, wEnable, shifting, adding, clk, reset, dataOutLo, dataOutHi, RsignNext, RsignCurr, newQ0);
    //ctrl inputs
    input wEnable, reset, clk, shifting, adding, load;
    //data inputs
    input [31:0] dataInLo, dataInHi;
    input newQ0;

    input RsignNext;
    output RsignCurr;
    output [31:0] dataOutLo, dataOutHi;

    //shifting logic (uses input newQ0 --> from control box)
    wire [31:0] nextValsHi, nextValsLo;
    assign nextValsHi = adding ? dataInHi : shifting ? {dataOutHi[30:0], dataOutLo[31]} : dataOutHi;

    //shifting low regs
    assign nextValsLo = shifting ? {dataOutLo[30:0], 1'b0} : {dataOutLo[31:1], ~dataInHi[31]};


    //for first initiation, Want to load data from inputs, but after that, we want to simply shift in the lower bits
    wire [31:0] DataforLowDFFs, DataforHighDFFS;
    assign DataforLowDFFs = load ? dataInLo : nextValsLo;
    assign DataforHighDFFS = load ? 32'b0 : nextValsHi;

    //bottom 32 of shift reg
    genvar i;
    generate 
        for (i = 0; i < 32; i = i+1) begin : genLo
            dffe_ref dffe(.q(dataOutLo[i]), .d(DataforLowDFFs[i]), .clk(clk), .en(wEnable), .clr(reset));
        end
    endgenerate

    //top 32 of shift reg
    generate 
        for (i = 0; i < 32; i = i+1) begin : genHi
            dffe_ref dffe(.q(dataOutHi[i]), .d(DataforHighDFFS[i]), .clk(clk), .en(wEnable), .clr(reset));
        end
    endgenerate

    //sign bit register and logic
    wire signInput;
    assign signInput = load ? 1'b0 : shifting ? dataOutHi[31] : (adding ? RsignNext : RsignCurr);
    dffe_ref remainderSign(.q(RsignCurr), .d(signInput), .clk(clk), .en(1'b1), .clr(reset));
    
endmodule