module contador_ud13(
    input         CLK,
    input         RST,    // ativo em 0
    input         U,      // 1 = UP (0->12), 0 = DOWN (12->0)
    output  [3:0] Q       // Q[3] = MSB, Q[0] = LSB
);
// Fios auxiliares
    wire T3, T2, T1, T0;

// Condicao de troca de cada bit
// Subindo:   o bit n troca quando todos os bits abaixo dele sao 1
// Descendo:  o bit n troca quando todos os bits abaixo dele sao 0
    assign T0 = 1'b1;
    assign T1 = (U & Q[0]) | ~(U | Q[0]);
    assign T2 = (U & Q[0] & Q[1]) | ~(U | Q[0] | Q[1]);
    assign T3 = (U & Q[0] & Q[1] & Q[2]) | ~(U | Q[0] | Q[1] | Q[2]);

// Instanciacao dos 4 Flip-Flops tipo T (t, clk, pre, clr, q)
    tff ff0 (T0, CLK, 1'b1, RST, Q[0]);
    tff ff1 (T1, CLK, 1'b1, RST, Q[1]);
    tff ff2 (T2, CLK, 1'b1, RST, Q[2]);
    tff ff3 (T3, CLK, 1'b1, RST, Q[3]);

endmodule
