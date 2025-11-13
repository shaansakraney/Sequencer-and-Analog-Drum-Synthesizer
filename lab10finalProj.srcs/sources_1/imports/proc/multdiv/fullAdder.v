module fullAdderM(data_operandA, data_operandB, sub, ans, isNotEqual, isLessThan, MSBout);
    
    input [31:0] data_operandA, data_operandB;
    input sub; //maybe update width?
    
    output [31:0] ans;
    output isNotEqual, isLessThan, MSBout;

    wire [7:0] A0, A1, A2, A3, B0, B1, B2, B3;

    assign A0[7:0] = data_operandA[7:0];
    assign A1[7:0] = data_operandA[15:8];
    assign A2[7:0] = data_operandA[23:16];
    assign A3[7:0] = data_operandA[31:24];

    wire [31:0] BsubMod;  
    //xors every B bit with sub to automatically invert if sub=1, 
    //else sub = 0 and B stays same;
    genvar i;
    generate
        for (i=0; i<32; i=i+1) begin : subtractCalc 
            xor oneComp(BsubMod[i], data_operandB[i], sub);
        end
    endgenerate

    assign B0[7:0] = BsubMod[7:0];
    assign B1[7:0] = BsubMod[15:8];
    assign B2[7:0] = BsubMod[23:16];
    assign B3[7:0] = BsubMod[31:24];

    //carryIn wires
    wire Cout8, Cout16, Cout24, Cout31, Cout32;

    //Gf and Pf connectors
    wire Gf0, Gf1, Gf2, Gf3, Pf0, Pf1, Pf2, Pf3;
    wire [3:0] Gfbus, Pfbus;
    assign Gfbus = {Gf3, Gf2, Gf1, Gf0};
    assign Pfbus = {Pf3, Pf2, Pf1, Pf0};

    //carry out calc
    // vars: c0, G, P, c8, c16, c24, c32
    CarryCalc allCarrys(.c0(sub), .G(Gfbus), .P(Pfbus), .c8(Cout8), .c16(Cout16), .c24(Cout24), .c32(Cout32));

    //chained CLAs
    CLA_8 lsb(.Ci(sub), .Xi(A0), .Yi(B0), .Sum(ans[7:0]), .Gf(Gf0), .Pf(Pf0), .C31());
    CLA_8 lsb2(.Ci(Cout8), .Xi(A1), .Yi(B1), .Sum(ans[15:8]), .Gf(Gf1), .Pf(Pf1), .C31());
    CLA_8 msb2(.Ci(Cout16), .Xi(A2), .Yi(B2), .Sum(ans[23:16]), .Gf(Gf2), .Pf(Pf2), .C31());
    CLA_8 msb(.Ci(Cout24), .Xi(A3), .Yi(B3), .Sum(ans[31:24]), .Gf(Gf3), .Pf(Pf3), .C31(Cout31));

    //overflow
    //xor ovf(overflow, Cout31, Cout32);
    
    //Modifying overflow for multiplier bonus bit
    assign MSBout = Cout32;
    
    //isNotEqual
    //OR all result bits together to check if equal
    //keeping gates <8 in = 
    wire[4:0] EQcomp;
    or eq0(EQcomp[0], ans[7], ans[6], ans[5], ans[4], ans[3], ans[2], ans[1], ans[0]);
    or eq1(EQcomp[1], ans[15], ans[14], ans[13], ans[12], ans[11], ans[10], ans[9], ans[8]);
    or eq2(EQcomp[2], ans[23], ans[22], ans[21], ans[20], ans[19], ans[18], ans[17], ans[16]);
    or eq3(EQcomp[3], ans[31], ans[30], ans[29], ans[28], ans[27], ans[26], ans[25], ans[24]);
    or eqFinal(isNotEqual, EQcomp[0], EQcomp[1], EQcomp[2], EQcomp[3]);

    //isLessThan
    wire overflow;
    assign overflow = MSBout;
    xor less_than(isLessThan, ans[31], overflow);


endmodule