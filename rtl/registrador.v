module registrador( 
    input i, CLK, PRE, CLR,
    output [3:0] Q
);

// Instanciação dos 4 Flip-Flops tipo D
dff ff0(i,CLK,PRE,CLR,Q[0]);
dff ff1(Q[0],CLK,PRE,CLR,Q[1]);
dff ff2(Q[1],CLK,PRE,CLR,Q[2]);
dff ff3(Q[2],CLK,PRE,CLR,Q[3]);

endmodule
