module dControl (clk, Rmsb, count, add, sub, ready, newQ0);
    input clk, Rmsb;
    input [6:0] count;
    output add, sub, ready, newQ0;

    wire step;
    assign step = count[0];

    //new quotient bit;
    assign newQ0 = ~step ? ~Rmsb : 1'b0;

    assign add = step;
    assign sub = step & ~Rmsb;

    assign ready = count[6]; 

endmodule