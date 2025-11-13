module CLA_8(Ci, Xi, Yi, Sum, Gf, Pf, C31);
    input Ci;
    input [7:0] Xi, Yi;
    output Gf, Pf, C31;
    output [7:0] Sum;

    //P and G func wires
    wire p0, p1, p2, p3, p4, p5, p6, p7;
    wire g0, g1, g2, g3, g4, g5, g6, g7;
    
    //C func mini answers
    wire c1,c2,c3,c4,c5,c6,c7,c8;
    
    //wires for the PnGn and PnCi terms
    wire c1a, c2a, c2b, c3a, c3b, c3c;
    wire c4a, c4b, c4c, c4d, c5a, c5b, c5c, c5d, c5e;
    wire c6a, c6b, c6c, c6d, c6e, c6f, c7a, c7b, c7c, c7d, c7e, c7f, c7g;
    wire c8a, c8b, c8c, c8d, c8e, c8f, c8g, c8h;

    //c1
    and c1sca(c1a, p0, Ci);
    or C1calc(c1, c1a, g0);
    //c2
    and c2sca(c2a, p1, p0, Ci);
    and c2scb(c2b, p1, g0);
    or C2calc(c2, c2a, c2b, g1);
    //c3
    and c3sca(c3a, p2, p1, p0, Ci);
    and c3scb(c3b, p2, p1, g0);
    and c3scc(c3c, p2, g1);
    or C3calc(c3, c3a, c3b, c3c, g2);
    //c4
    and c4sca(c4a, p3, p2, p1, p0, Ci);
    and c4scb(c4b, p3, p2, p1, g0);
    and c4scc(c4c, p3, p2, g1);
    and c4scd(c4d, p3, g2);
    or C4calc(c4, c4a, c4b, c4c, c4d, g3);
    //c5
    and c5sca(c5a, p4, p3, p2, p1, p0, Ci);
    and c5scb(c5b, p4, p3, p2, p1, g0);
    and c5scc(c5c, p4, p3, p2, g1);
    and c5scd(c5d, p4, p3, g2);
    and c5sce(c5e, p4, g3);
    or C5calc(c5, c5a, c5b, c5c, c5d, c5e, g4);
    //c6
    and c6sca(c6a, p5, p4, p3, p2, p1, p0, Ci);
    and c6scb(c6b, p5, p4, p3, p2, p1, g0);
    and c6scc(c6c, p5, p4, p3, p2, g1);
    and c6scd(c6d, p5, p4, p3, g2);
    and c6sce(c6e, p5, p4, g3);
    and c6scf(c6f, p5, g4);
    or C6calc(c6, c6a, c6b, c6c, c6d, c6e, c6f, g5);
    //c7
    and c7sca(c7a, p6, p5, p4, p3, p2, p1, p0, Ci);
    and c7scb(c7b, p6, p5, p4, p3, p2, p1, g0);
    and c7scc(c7c, p6, p5, p4, p3, p2, g1);
    and c7scd(c7d, p6, p5, p4, p3, g2);
    and c7sce(c7e, p6, p5, p4, g3);
    and c7scf(c7f, p6, p5, g4);
    and c7scg(c7g, p6, g5);
    or C7calc(c7, c7a, c7b, c7c, c7d, c7e, c7f, c7g, g6);
    //c8
    and c8sca(c8a, p7, p6, p5, p4, p3, p2, p1, p0, Ci);
    and c8scb(c8b, p7, p6, p5, p4, p3, p2, p1, g0);
    and c8scc(c8c, p7, p6, p5, p4, p3, p2, g1);
    and c8scd(c8d, p7, p6, p5, p4, p3, g2);
    and c8sce(c8e, p7, p6, p5, p4, g3);
    and c8scf(c8f, p7, p6, p5, g4);
    and c8scg(c8g, p7, p6, g5);
    and c8sch(c8h, p7, g6);
    or C8calc(c8, c8a, c8b, c8c, c8d, c8e, c8f, c8g, c8h, g7);

    //P and G funcs
    and prop_block(Pf, p0, p1, p2, p3, p4, p5, p6, p7);
    or gen_block(Gf, g7, c8h, c8g, c8f, c8e, c8d, c8c, c8b);

    //all g vals
    and gi0(g0, Xi[0], Yi[0]);
    and gi1(g1, Xi[1], Yi[1]);
    and gi2(g2, Xi[2], Yi[2]);
    and gi3(g3, Xi[3], Yi[3]);
    and gi4(g4, Xi[4], Yi[4]);
    and gi5(g5, Xi[5], Yi[5]);
    and gi6(g6, Xi[6], Yi[6]);
    and gi7(g7, Xi[7], Yi[7]);
    //all p vals.
    or pi0(p0, Xi[0], Yi[0]);
    or pi1(p1, Xi[1], Yi[1]);
    or pi2(p2, Xi[2], Yi[2]);
    or pi3(p3, Xi[3], Yi[3]);
    or pi4(p4, Xi[4], Yi[4]);
    or pi5(p5, Xi[5], Yi[5]);
    or pi6(p6, Xi[6], Yi[6]);
    or pi7(p7, Xi[7], Yi[7]);


    // sum calc (XOR is ok right??)
    xor sum0(Sum[0], Xi[0],Yi[0],Ci);
    xor sum1(Sum[1], Xi[1],Yi[1],c1);
    xor sum2(Sum[2], Xi[2],Yi[2],c2);
    xor sum3(Sum[3], Xi[3],Yi[3],c3);
    xor sum4(Sum[4], Xi[4],Yi[4],c4);
    xor sum5(Sum[5], Xi[5],Yi[5],c5);
    xor sum6(Sum[6], Xi[6],Yi[6],c6);
    xor sum7(Sum[7], Xi[7],Yi[7],c7);

    //calc C31 (only useful for block 3 calculating overflow)
    assign C31 = c7;
endmodule