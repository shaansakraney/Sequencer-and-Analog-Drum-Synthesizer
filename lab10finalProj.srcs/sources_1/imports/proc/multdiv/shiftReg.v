module shiftReg(dataInLo, dataInHi, load, wEnable, shifting, adding, clk, reset, dataOutLo, dataOutHi, currSignBit, currSidecar);
    //ctrl inputs
    input wEnable, reset, clk, shifting, adding, load;
    //data inputs
    input currSignBit;
    input [31:0] dataInLo, dataInHi;

    output [31:0] dataOutLo, dataOutHi;
    output currSidecar;

    wire [1:0] replacementBits;
    assign replacementBits = {currSignBit, currSignBit};
    
    //shifting logic (uses input for current bonus and sidecar bits)
    wire [31:0] nextValsHi, nextValsLo;
    assign nextValsHi = adding ? dataInHi : shifting ? {replacementBits, dataOutHi[31:2]} : dataOutHi;

    assign nextValsLo[31:30] = shifting ? dataOutHi[1:0] : dataOutLo[31:30];
    assign nextValsLo[29:0] = shifting ? dataOutLo[31:2] : dataOutLo[29:0];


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

    //sidecar register
    wire sidecarInput;
    assign sidecarInput = load ? 1'b0 : shifting ? dataOutLo[1] : currSidecar;
    dffe_ref sidecar(.q(currSidecar), .d(sidecarInput), .clk(clk), .en(wEnable), .clr(reset));

    //bonus bit
endmodule