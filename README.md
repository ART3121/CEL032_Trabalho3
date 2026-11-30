# Sistema Digital de Controle de Estacionamento Inteligente

Trabalho Prático III da disciplina CEL032 (Circuitos Lógicos), UFJF.

Circuito digital que controla um estacionamento de 12 vagas. Ele conta os veículos, bloqueia a entrada quando o estacionamento está lotado e a saída quando está vazio, indica o estado por LEDs e guarda as quatro últimas movimentações. Como pede o roteiro, contador e registrador são feitos só com flip-flops e portas lógicas, descritos em Verilog estrutural.

## Estrutura

```
rtl/
  top_level.v      sistema completo: detecção de vazio/lotado, cancelas, relógio, latch de direção e LEDs
  contador_ud13.v  contador crescente/decrescente de 4 bits (0 a 12) com flip-flops T
  registrador.v    registrador de deslocamento de 4 bits com flip-flops D
  tff.v            flip-flop T com clear e preset assíncronos
  dff.v            flip-flop D com clear e preset assíncronos
  top_placa.v      ligação do top_level aos periféricos da placa DE2-115
tb/
  top_level_tb.v   testbench com os casos do roteiro
CEL032_Trabalho3.spf  projeto da IDE AURORA
fpga.json             configuração da placa para a AURORA
```

## Sinais do `top_level`

| Sinal | Direção | Função |
|---|---|---|
| `E` | entrada | sensor de entrada, ativo em 0 |
| `S` | entrada | sensor de saída, ativo em 0 |
| `RESET` | entrada | zera ocupação e histórico, ativo em 0 |
| `CONT[3:0]` | saída | número de veículos (0 a 12) |
| `HIST[3:0]` | saída | últimas 4 movimentações (1 = entrada, 0 = saída); `HIST[0]` é a mais recente |
| `L` | saída | 1 quando está lotado |
| `LED_VM` | saída | vermelho: lotado |
| `LED_VD` | saída | verde: há carros e há vagas |
| `LED_AM` | saída | amarelo: vazio |

## Funcionamento

- A cancela de entrada abre com pedido de entrada e estacionamento não lotado: `ENT = ~(E | L)`. A de saída abre com pedido de saída e estacionamento não vazio: `SAI = ~(S | VAZIO)`.
- Não há relógio periódico. Cada movimentação autorizada gera um pulso em `CLK = ENT ^ SAI`, e os flip-flops atualizam na borda de descida, no fim do pulso.
- A direção da contagem fica guardada num latch SR de duas NAND (`U`), que vale 1 depois de uma entrada e 0 depois de uma saída. O mesmo `U` é o bit gravado no histórico.
- Lotado é `L = Q3 & Q2` (12 = 1100) e vazio é a NOR dos quatro bits.
- O RESET é assíncrono, porque só existe borda de relógio quando passa um veículo.

## Simulação

Pela IDE AURORA ou AURORA CLI, basta abrir o `CEL032_Trabalho3.spf` e simular. Pela linha de comando, com o Icarus Verilog:

```sh
iverilog -o sim tb/top_level_tb.v rtl/top_level.v rtl/contador_ud13.v rtl/tff.v rtl/dff.v rtl/registrador.v
vvp sim -fst
```

O testbench grava `top_level_tb.fst`, que pode ser aberto no Surfer da AURORA ou no GTKWave. Ele cobre os cinco casos do roteiro (entrada a partir de 0, saída bloqueada em 0, 11 para 12, entrada bloqueada em 12 e saída de 12 para 11), além do histórico e do RESET.

## Placa DE2-115

O `top_placa.v` usa os nomes de pinos padrão da Terasic.

| Placa | Função |
|---|---|
| `KEY[2]` | sensor de entrada |
| `KEY[1]` | sensor de saída |
| `KEY[0]` | RESET |
| `LEDR[17]` | lotado |
| `LEDG[7]` | vagas disponíveis |
| `LEDG[0]` | vazio (a placa não tem LED amarelo) |
| `LEDR[3:0]` | histórico |
| `HEX1 HEX0` | ocupação em decimal |
| `HEX5 HEX4` | vagas livres em decimal |

A conversão para os displays de 7 segmentos fica só nesse arquivo e não faz parte do circuito pedido no roteiro.

## Autores

Arthur Araújo Martins e Thiago Henrique Figueiredo.
