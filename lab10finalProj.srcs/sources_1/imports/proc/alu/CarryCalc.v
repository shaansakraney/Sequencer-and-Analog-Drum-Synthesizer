module CarryCalc(c0, G, P, c8, c16, c24, c32);
    input c0;
    input [3:0] G, P;
    output c8, c16, c24, c32;
    

    //c8
    wire pc8;
    and mc8(pc8, c0, P[0]);
    or finalcalc8(c8, pc8, G[0]);

    //c16
    wire pc16a, pc16b;
    and mc16a(pc16a, P[1], G[0]);
    and mc16b(pc16b, P[1], P[0], c0);
    or finalcalc16(c16, G[1], pc16a, pc16b);

    //c24
    wire pc24a, pc24b, pc24c;
    and mc24a(pc24a, P[2], G[1]);
    and mc24b(pc24b, P[2], P[1], G[0]);
    and mc24c(pc24c, P[2], P[1], P[0], c0);
    or finalcalc24(c24, G[2], pc24a, pc24b, pc24c);

    //c32
    wire pc32a, pc32b, pc32c, pc32d;
    and mc32a(pc32a, P[3], G[2]);
    and mc32b(pc32b, P[3], P[2], G[1]);
    and mc32c(pc32c, P[3], P[2], P[1], G[0]);
    and mc32d(pc32d, P[3], P[2], P[1], P[0], c0);
    or finalcalc32(c32, G[3], pc32a, pc32b, pc32c, pc32d);
    

endmodule