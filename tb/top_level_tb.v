`timescale 1ns / 1ps

// Testbench do controle de estacionamento (Trabalho III, CEL032)
// Situacoes da secao 5 do enunciado; o resultado e conferido na forma de onda.

module top_level_tb;

    reg        E, S, RESET;            // ativos em 0
    wire       L, LED_AM, LED_VM, LED_VD;
    wire [3:0] CONT, HIST;

    top_level dut (
        .E(E), .S(S), .RESET(RESET),
        .L(L), .LED_AM(LED_AM), .LED_VM(LED_VM), .LED_VD(LED_VD),
        .CONT(CONT), .HIST(HIST)
    );

    integer k;

// Pulso no sensor de entrada
    task entrada;
        begin
            E = 0; #10; E = 1; #10;
        end
    endtask

// Pulso no sensor de saida
    task saida;
        begin
            S = 0; #10; S = 1; #10;
        end
    endtask

// RESET (ativo em 0)
    task resetar;
        begin
            RESET = 0; #10; RESET = 1; #10;
        end
    endtask

    initial begin
        $dumpfile("top_level_tb.fst");
        $dumpvars(0, top_level_tb);

        E = 1; S = 1; RESET = 1;
        resetar;                                // ocupacao 0, historico 0000

        entrada;                                // caso 1: 0 + E -> 1, entrada autorizada

        resetar;
        saida;                                  // caso 2: 0 + S -> 0, saida bloqueada

        for (k = 0; k < 11; k = k + 1) entrada; // ocupacao vai a 11
        entrada;                                // caso 3: 11 + E -> 12, passa a lotado
        entrada;                                // caso 4: 12 + E -> 12, entrada bloqueada
        saida;                                  // caso 5: 12 + S -> 11, saida autorizada

        resetar;
        entrada; saida; entrada; entrada;       // historico E S E E -> HIST = 1011

        resetar;                                // RESET limpa ocupacao e historico

        #20;
        $finish;
    end

endmodule
