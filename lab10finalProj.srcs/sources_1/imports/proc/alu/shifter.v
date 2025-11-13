module shifter(shiftAmt, shiftRight, data, ans);
    input [4:0] shiftAmt;
    input shiftRight;
    input [31:0] data;

    output [31:0] ans;

    wire signBit, shift1, shift2, shift4, shift8, shift16;

    //preserves sign for SRA
    assign signBit = data[31];

    //splits amt wires for barrel shift
    assign shift1 = shiftAmt[0];
    assign shift2 = shiftAmt[1];
    assign shift4 = shiftAmt[2];
    assign shift8 = shiftAmt[3];
    assign shift16 =shiftAmt[4];

    //1 bit
    wire [31:0] L1shift, R1shift, post1shift, pre2shift;
    assign L1shift[0] = 1'b0;
    assign L1shift[31:1] = data[30:0];
        //right
    assign R1shift[31] = signBit;
    assign R1shift[30:0] = data[31:1];

    //calc left or right shift
    assign post1shift = shiftRight ? R1shift : L1shift;
    //calc if shifting by 1 or not
    assign pre2shift = shift1 ? post1shift : data;


    //2 bit
    wire [31:0] L2shift, R2shift, post2shift, pre4shift;
    assign L2shift[1:0] = 2'b0;
    assign L2shift[31:2] = pre2shift[29:0];
        //right
    assign R2shift[31:30] = {2{pre2shift[31]}}; //syntax is chill?
    assign R2shift[29:0] = pre2shift[31:2];

    //calc left or right shift
    assign post2shift = shiftRight ? R2shift : L2shift;
    //calc shifting here or not
    assign pre4shift = shift2 ? post2shift : pre2shift;


    //4 bit
    wire [31:0] L4shift, R4shift, post4shift, pre8shift;
    assign L4shift[3:0] = 4'b0;
    assign L4shift[31:4] = pre4shift[27:0];
        //right
    assign R4shift[31:28] = {4{pre4shift[31]}};
    assign R4shift[27:0] = pre4shift[31:4];

    //calc left or right
    assign post4shift = shiftRight ? R4shift : L4shift;
    //calc shift or not
    assign pre8shift = shift4 ? post4shift : pre4shift;


    //8 bit
    wire [31:0] L8shift, R8shift, post8shift, pre16shift;
    assign L8shift[7:0] = 8'b0;
    assign L8shift[31:8] = pre8shift[23:0];
        //right
    assign R8shift[31:24] = {8{pre8shift[31]}};
    assign R8shift[23:0] = pre8shift[31:8];

    //calc left or right
    assign post8shift = shiftRight ? R8shift : L8shift;
    //calc shift or no
    assign pre16shift = shift8 ? post8shift : pre8shift;


    //16 bit
    wire [31:0] L16shift, R16shift, post16shift;
    assign L16shift[15:0] = 16'b0;
    assign L16shift[31:16] = pre16shift[15:0];
        //right
    assign R16shift[31:16] = {16{pre16shift[31]}};
    assign R16shift[15:0] = pre16shift[31:16];

    //calc left or right
    assign post16shift = shiftRight ? R16shift : L16shift;
    //calc shift or no
    assign ans = shift16 ? post16shift : pre16shift;
    
endmodule