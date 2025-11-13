module dec5to32(sel, enable, out);
    input [4:0] sel;
    input enable;
    output [31:0] out;

    assign out = enable << sel;
endmodule