module logicCalc(dataA, dataB, isOr, ans);
    input [31:0] dataA, dataB;
    input isOr;

    output [31:0] ans;

    genvar i;
    wire[31:0] andAns, orAns;
    generate
        for (i=0; i<32; i=i+1) begin : logicCalc
            and andGate(andAns[i], dataA[i], dataB[i]);
            or orGate(orAns[i], dataA[i], dataB[i]);
        end
    endgenerate
    

    assign ans = isOr ? orAns : andAns;

endmodule