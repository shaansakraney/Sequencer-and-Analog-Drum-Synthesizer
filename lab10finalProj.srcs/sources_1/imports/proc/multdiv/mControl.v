module mControl (clk, qbus, count, add, sub, shift, ready);
    input clk;
    input [2:0] qbus;
    input [5:0] count;
    output add, sub, shift, ready;
    wire addnothing;
    //sub and add nothing logic (for this step)
    assign sub = qbus[2];
    //xnor checkEqual(addnothing, qbus[2], qbus[1], qbus[0]); 3 bit xnor doesnt work, changing it. 
    wire allzero, allone;
    wire notq2, notq1, notq0;
    //not vals for qbus
    assign notq2 = ~qbus[2];
    assign notq1 = ~qbus[1];
    assign notq0 = ~qbus[0];

    and checkzero(allzero, notq2, notq1, notq0);
    and checkone(allone, qbus[2], qbus[1], qbus[0]);
    or checkAdd(addnothing, allzero, allone);


    //shift or no? for multiplicand
    wire shift1, shift2;
    
    and checkShift1(shift1, qbus[2], notq1, notq0);
    and checkShift2(shift2, notq2, qbus[1], qbus[0]);
    or shiftAns(shift, shift1, shift2);

    assign ready = count[5];

    //making add time dependent
    assign add = ~addnothing & ~count[0];

endmodule