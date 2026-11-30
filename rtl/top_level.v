module top_level(
    input        E,S,RESET,
    output       L, LED_AM,LED_VM,LED_VD,
    output [3:0] CONT,
    output [3:0] HIST
);

// Fios Auxiliares
    wire VAZIO, ENT, SAI, CLK, U, UN;

// Detecção de Lotação: Lotado: (1100) e Vazio (0000)
    assign L = CONT[3] & CONT[2];
    assign VAZIO = ~(CONT[3] | CONT[2] | CONT[1] | CONT[0]);

// Cancelas
    assign ENT = ~(E | L);
    assign SAI = ~(S | VAZIO);

// Definição do Clock: Um pulso por movimentação aurotizada
    assign CLK = ENT ^ SAI;

// Direção do Contador
    assign U  = ~(E & UN);
    assign UN = ~(S & U);

// LEDs
    assign LED_VM = L;
    assign LED_AM = VAZIO;
    assign LED_VD = ~(L | VAZIO);

// Contador e Registrador ( Instanciamento )
    contador_ud13 u_cont(CLK,RESET,U,CONT);
    registrador   u_reg (U,CLK,1'b1, RESET, HIST);

endmodule