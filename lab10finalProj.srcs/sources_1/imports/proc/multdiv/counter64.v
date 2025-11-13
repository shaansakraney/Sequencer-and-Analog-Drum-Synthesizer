module counter64(clk, reset, ans);
    input clk, reset;
    output [6:0] ans;

    wire q0, q1, q2, q3, q4, q5, q6;
    wire nq0, nq1, nq2, nq3, nq4, nq5, nq6;
    wire d0, d1, d2, d3, d4, d5, d6;

    not negq0(nq0, q0);
    not negq1(nq1, q1);
    not negq2(nq2, q2);
    not negq3(nq3, q3);
    not negq4(nq4, q4);
    not negq5(nq5, q5);
    not negq6(nq6, q6);


    dffe_ref out0(.q(q0), .d(nq0), .clk(clk), .en(1'b1), .clr(reset));
    dffe_ref out1(.q(q1), .d(nq1), .clk(nq0), .en(1'b1), .clr(reset));
    dffe_ref out2(.q(q2), .d(nq2), .clk(nq1), .en(1'b1), .clr(reset));
    dffe_ref out3(.q(q3), .d(nq3), .clk(nq2), .en(1'b1), .clr(reset));
    dffe_ref out4(.q(q4), .d(nq4), .clk(nq3), .en(1'b1), .clr(reset));
    dffe_ref out5(.q(q5), .d(nq5), .clk(nq4), .en(1'b1), .clr(reset));
    dffe_ref out6(.q(q6), .d(nq6), .clk(nq5), .en(1'b1), .clr(reset));
    
    assign ans = {q6, q5, q4, q3, q2, q1, q0};
endmodule