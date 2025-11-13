module nCount64(clk, reset, ans, wEn);
    input clk, reset, wEn;
    output [7:0] ans;

    wire q0, q1, q2, q3, q4, q5, q6, q7;
    wire d0, d1, d2, d3, d4, d5, d6, d7;

    assign d0 = ~q0;

    assign d1 = q1 ^ q0;
    assign d2 = q2 ^ (q1 & q0);
    assign d3 = q3 ^ (q2 & q1 & q0);
    assign d4 = q4 ^ (q3 & q2 & q1 & q0);
    assign d5 = q5 ^ (q4 & q3 & q2 & q1 & q0);
    assign d6 = q6 ^ (q5 & q4 & q3 & q2 & q1 & q0);
    assign d7 = q7 ^ (q6 & q5 & q4 & q3 & q2 & q1 & q0);


    dffe_ref out0(.q(q0), .d(d0), .clk(clk), .en(wEn), .clr(reset));
    dffe_ref out1(.q(q1), .d(d1), .clk(clk), .en(wEn), .clr(reset));
    dffe_ref out2(.q(q2), .d(d2), .clk(clk), .en(wEn), .clr(reset));
    dffe_ref out3(.q(q3), .d(d3), .clk(clk), .en(wEn), .clr(reset));
    dffe_ref out4(.q(q4), .d(d4), .clk(clk), .en(wEn), .clr(reset));
    dffe_ref out5(.q(q5), .d(d5), .clk(clk), .en(wEn), .clr(reset));  
    dffe_ref out6(.q(q6), .d(d6), .clk(clk), .en(wEn), .clr(reset));  
    dffe_ref out7(.q(q7), .d(d7), .clk(clk), .en(wEn), .clr(reset));  


    assign ans = {q7, q6, q5, q4, q3, q2, q1, q0};

endmodule