// Top para a placa DE2-115 (Cyclone IV E)
// Liga o top_level aos perifericos da placa. Os nomes das portas seguem o
// padrao da Terasic (DE2_115_pin_assignments), para usar o arquivo de pinos oficial.
//
// Entradas
//   KEY[2] = E      sensor de entrada  (botao, ativo em 0)
//   KEY[1] = S      sensor de saida    (botao, ativo em 0)
//   KEY[0] = RESET                     (botao, ativo em 0)
//
// Saidas
//   LEDR[17]   = vermelho, lotado
//   LEDG[7]    = verde, vagas disponiveis (nem vazio nem lotado)
//   LEDG[0]    = amarelo, vazio (a placa nao tem LED amarelo)
//   LEDR[3:0]  = historico, LEDR[0] = movimentacao mais recente (1 = entrada, 0 = saida)
//   HEX1 HEX0  = ocupacao em decimal (0 a 12)
//   HEX5 HEX4  = vagas livres em decimal (12 a 0)
//   HEX7 HEX6 HEX3 HEX2 = apagados

module top_placa(
    input         CLOCK_50,     // nao usado: o circuito e sincronizado pelos proprios pulsos
    input  [3:0]  KEY,
    input  [17:0] SW,           // nao usado
    output [17:0] LEDR,
    output [8:0]  LEDG,
    output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

// Fios Auxiliares
    wire       L, LED_AM, LED_VM, LED_VD;
    wire [3:0] CONT, HIST;
    wire [3:0] VAGAS;
    wire       DEZ_OC, DEZ_VG;
    wire [3:0] UNI_OC, UNI_VG;

// Sistema de controle do estacionamento
    top_level u_top (
        .E      (KEY[2]),
        .S      (KEY[1]),
        .RESET  (KEY[0]),
        .L      (L),
        .LED_AM (LED_AM),
        .LED_VM (LED_VM),
        .LED_VD (LED_VD),
        .CONT   (CONT),
        .HIST   (HIST)
    );

// LEDs
    assign LEDR[17]    = LED_VM;
    assign LEDR[16:4]  = 13'b0;
    assign LEDR[3:0]   = HIST;

    assign LEDG[8]     = 1'b0;
    assign LEDG[7]     = LED_VD;
    assign LEDG[6:1]   = 6'b0;
    assign LEDG[0]     = LED_AM;

// Ocupacao em decimal: dezena e 1 de 10 a 12 (1010, 1011, 1100)
    assign DEZ_OC = CONT[3] & (CONT[2] | CONT[1]);
    assign UNI_OC = DEZ_OC ? (CONT - 4'd10) : CONT;

// Vagas livres em decimal
    assign VAGAS  = 4'd12 - CONT;
    assign DEZ_VG = VAGAS[3] & (VAGAS[2] | VAGAS[1]);
    assign UNI_VG = DEZ_VG ? (VAGAS - 4'd10) : VAGAS;

// Displays de 7 segmentos (dezena apagada quando e 0)
    dec7seg d0 (UNI_OC,                        HEX0);
    dec7seg d1 (DEZ_OC ? 4'd1 : 4'hF,          HEX1);
    dec7seg d4 (UNI_VG,                        HEX4);
    dec7seg d5 (DEZ_VG ? 4'd1 : 4'hF,          HEX5);

    assign HEX2 = 7'h7F;
    assign HEX3 = 7'h7F;
    assign HEX6 = 7'h7F;
    assign HEX7 = 7'h7F;

endmodule


// Decodificador BCD para 7 segmentos, ativo em 0 (como na DE2-115)
// Saida: SEG[6:0] = g f e d c b a. Valores acima de 9 apagam o display.
module dec7seg(
    input      [3:0] N,
    output reg [6:0] SEG
);
    always @(*) begin
        case (N)
            4'd0:    SEG = 7'b1000000;
            4'd1:    SEG = 7'b1111001;
            4'd2:    SEG = 7'b0100100;
            4'd3:    SEG = 7'b0110000;
            4'd4:    SEG = 7'b0011001;
            4'd5:    SEG = 7'b0010010;
            4'd6:    SEG = 7'b0000010;
            4'd7:    SEG = 7'b1111000;
            4'd8:    SEG = 7'b0000000;
            4'd9:    SEG = 7'b0010000;
            default: SEG = 7'b1111111;
        endcase
    end
endmodule
