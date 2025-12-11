// Sistema de enchimento e vedação de garrafas - Top Level
module TopLevel (
    input wire MAX10_CLK1_50,    // Clock de 50MHz
    input wire [1:0] KEY,        // Botões [0]=START, [1]=RESET
    input wire [9:0] SW,         // Chaves de entrada para sinais e controle
    output wire [9:0] LEDR,      // LEDs para status do sistema
    output wire [6:0] HEX0,      // Display 7-seg: unidade rolhas
    output wire [6:0] HEX1,      // Display 7-seg: dezena rolhas
    output wire [6:0] HEX2,      // Display 7-seg: unidade dúzias
    output wire [6:0] HEX3,      // Display 7-seg: dezena dúzias
    output wire [6:0] HEX4,      // Display 7-seg: unidade garrafas
    output wire [6:0] HEX5       // Display 7-seg: dezena garrafas
);

    wire CLKMAX = MAX10_CLK1_50;  // Clock bruto de 50MHz
    wire CLK;                      // Clock dividido
    wire SYS_RST = ~KEY[1];        // Reset
    
    // Divisor de frequência para reduzir velocidade do clock
    DivisorFrequencia div_freq (
        .C(CLKMAX),  // Clock de entrada (50MHz)
        .R(SYS_RST),  // Reset
        .L(CLK)       // Clock dividido de saída
    );
    
    // Detecção de borda do botão START (KEY[0])
    wire KEY0P = ~KEY[0];
    wire START;                   // Pulso de START
    
    LevelToPulse detector_start (
        .Clock(CLK),
        .Reset(SYS_RST),
        .Level(KEY0P),  // Sinal em nível do botão
        .Pulse(START)   // Pulso de 1 ciclo quando botão é pressionado
    );
    
    wire SG = SW[0];  // Sensor de garrafa
    wire SN = SW[1];  // Sensor de nível
    
    // Sinais de inspeção de garrafa (com detecção de borda)
    wire APROVADON = SW[2];
    wire DESCARTEN = SW[3];
    wire APROVADOP;
    wire DESCARTEP;
    
    LevelToPulse detector_aprov (
        .Clock(CLK),
        .Reset(SYS_RST),
        .Level(APROVADON),
        .Pulse(APROVADOP)
    );
    
    LevelToPulse detector_reprov (
        .Clock(CLK),
        .Reset(SYS_RST),
        .Level(DESCARTEN),
        .Pulse(DESCARTEP)
    );
    
    // Adição manual de rolha (com detecção de borda)
    wire ADD_ROLHA_MANUALN = SW[7];
    wire ADD_ROLHA_MANUALP;
    
    LevelToPulse detector_add_rolha (
        .Clock(CLK),
        .Reset(SYS_RST),
        .Level(ADD_ROLHA_MANUALN),
        .Pulse(ADD_ROLHA_MANUALP)
    );
    
    // Sinais internos do sistema
    wire enable_enchimento, enable_vedacao, enable_inspecao;  // Habilitações
    wire fim_enchimento, fim_vedacao, fim_inspecao;           // Sinais de término
    wire garrafa_ok, sc_pulse;                               // Status inspeção
    wire dec_rolha;                                          // Decrementa rolha
    wire [4:0] rolhas_disp;                                  // Contador de rolhas
    wire rv;                                                 // Reservatório vazio
    wire M, EV, VE, DSC, ALARME, DISP;                       // Saídas de controle
    
    // Controladora principal - gerencia sequência do processo
    FsmControladora ctrl (
        .clk(CLK),
        .reset(SYS_RST),
        .START(START),
        .FIM_ENCHIMENTO(fim_enchimento),
        .FIM_VEDACAO(fim_vedacao),
        .FIM_INSPECAO(fim_inspecao),
        .ENABLE_ENCHIMENTO(enable_enchimento),
        .ENABLE_VEDACAO(enable_vedacao),
        .ENABLE_INSPECAO(enable_inspecao)
    );
    
    // Gerenciador de estoque de rolhas
    GerenciadorRolhas ger_rolhas (
        .clk(CLK),
        .reset(SYS_RST),
        .START(START),                // Inicializa contadores
        .DEC_ROLHA(dec_rolha),        // Decrementa ao usar rolha
        .ADD_ROLHA_MANUAL(ADD_ROLHA_MANUAL),  // Adição manual
        .rolhas_disp(rolhas_disp),    // Quantidade disponível
        .DISP(DISP),                  // Dispensador ativo
        .RV(rv)                       // Sinal de reservatório vazio
    );
    
    // Controle do motor
    FsmMotor fsm_motor (
        .clk(CLK),
        .reset(SYS_RST),
        .ENABLE_ENCHIMENTO(enable_enchimento),
        .RV(rv),      // Para motor se reservatório vazio
        .EV(EV),      // Para motor se há garrafa na posição de enchimento
        .M(M)         // Saída para ligar motor
    );
    
    // Controle do enchimento
    FsmEnchimento fsm_ench (
        .clk(CLK),
        .reset(SYS_RST),
        .ENABLE_ENCHIMENTO(enable_enchimento),
        .SG(SG),      // Garrafa para encher
        .SN(SN),      // Para quando nível for atingido
        .EV(EV),      // Abre válvula de enchimento
        .FIM_ENCHIMENTO(fim_enchimento)
    );
    
    // Controle da vedação
    FsmVedacao fsm_ved (
        .clk(CLK),
        .reset(SYS_RST),
        .ENABLE_VEDACAO(enable_vedacao),
        .RV(rv),      // Verifica se há rolhas disponíveis
        .VE(VE),      // Ativa vedação
        .DEC_ROLHA(dec_rolha),  // Sinal para usar uma rolha
        .ALARME(ALARME),        // Aciona alarme se faltar rolha
        .FIM_VEDACAO(fim_vedacao)
    );
    
    // Controle da inspeção
    FsmInspecao fsm_insp (
        .clk(CLK),
        .reset(SYS_RST),
        .ENABLE_INSPECAO(enable_inspecao),
        .APROVADO(APROVADOP),  // Sinal de garrafa aprovada
        .DESCARTE(DESCARTEP),  // Sinal de garrafa reprovada
        .DSC(DSC),                  // Flag de descarte
        .GARRAFA_OK(garrafa_ok),    // Indica garrafa aprovada
        .SC_PULSE(sc_level),        // Pulso de decisão tomada
        .FIM_INSPECAO(fim_inspecao)
    );

    // Sinal de decisão tomada (com detecção de borda)
	 wire sc_level;
	 LevelToPulse detector_sc (
		  .Clock(CLK),
		  .Reset(SYS_RST),
		  .Level(sc_level),
		  .Pulse(sc_pulse)
	 );
    
    // Contadores de produção (garrafas e dúzias)
    wire [3:0] cont_garrafas;   // Conta garrafas individuais (0-11)
    wire [3:0] cont_duzias;     // Conta dúzias completas
    wire carry_garrafas;        // Carry quando atinge 12 garrafas
    wire reset_contadores;      // Reset dos contadores
    wire inc_garrafa;           // Incrementa contador de garrafas
    
    assign reset_contadores = SYS_RST | START;  // Reset no reset ou novo START
    assign inc_garrafa = sc_pulse && garrafa_ok;  // Incrementa apenas garrafas aprovadas
    
    // Contador de garrafas
    Contador12G cont_12garrafas (
        .clk(CLK),
        .rst(reset_contadores),
        .inc(inc_garrafa),
        .q(cont_garrafas),
        .carry(carry_garrafas)  // Ativa quando completa 12 garrafas
    );
    
    // Contador de dúzias
    ContadorDuzias cont_duzias_inst (
        .clk(CLK),
        .rst(reset_contadores),
        .inc(carry_garrafas),  // Incrementa a cada 12 garrafas
        .q(cont_duzias)
    );
    
    // Conversão de valores para BCD e display 7 segmentos
    
    wire [3:0] rolhas_un, rolhas_dez;
    
    BinarioParaBCD bcd_rolhas (
        .binario({3'b0, rolhas_disp}),
        .bcd_dezenas(rolhas_dez),
        .bcd_unidades(rolhas_un)
    );
    
    // Display unidades de rolhas (HEX0)
    Decodificador7Seg dec_rolha_un (
        .entrada_bcd(rolhas_un),
        .seg_a(HEX0[0]), .seg_b(HEX0[1]), .seg_c(HEX0[2]), .seg_d(HEX0[3]),
        .seg_e(HEX0[4]), .seg_f(HEX0[5]), .seg_g(HEX0[6])
    );
    
    // Display dezenas de rolhas (HEX1)
    Decodificador7Seg dec_rolha_dez (
        .entrada_bcd(rolhas_dez),
        .seg_a(HEX1[0]), .seg_b(HEX1[1]), .seg_c(HEX1[2]), .seg_d(HEX1[3]),
        .seg_e(HEX1[4]), .seg_f(HEX1[5]), .seg_g(HEX1[6])
    );
    
    // Para dúzias
    wire [3:0] duzias_un, duzias_dez;
    
    BinarioParaBCD bcd_duzias (
        .binario({4'b0, cont_duzias}),
        .bcd_dezenas(duzias_dez),
        .bcd_unidades(duzias_un)
    );
    
    // Display unidades de dúzias (HEX2)
    Decodificador7Seg dec_duzias_un (
        .entrada_bcd(duzias_un),
        .seg_a(HEX2[0]), .seg_b(HEX2[1]), .seg_c(HEX2[2]), .seg_d(HEX2[3]),
        .seg_e(HEX2[4]), .seg_f(HEX2[5]), .seg_g(HEX2[6])
    );
    
    // Display dezenas de dúzias (HEX3)
    Decodificador7Seg dec_duzias_dez (
        .entrada_bcd(duzias_dez),
        .seg_a(HEX3[0]), .seg_b(HEX3[1]), .seg_c(HEX3[2]), .seg_d(HEX3[3]),
        .seg_e(HEX3[4]), .seg_f(HEX3[5]), .seg_g(HEX3[6])
    );
    
    // Para garrafas
    wire [3:0] garrafas_un, garrafas_dez;
    
    BinarioParaBCD bcd_garrafas (
        .binario({4'b0, cont_garrafas}),
        .bcd_dezenas(garrafas_dez),
        .bcd_unidades(garrafas_un)
    );
    
    // Display unidades de garrafas (HEX4)
    Decodificador7Seg dec_garrafas_un (
        .entrada_bcd(garrafas_un),
        .seg_a(HEX4[0]), .seg_b(HEX4[1]), .seg_c(HEX4[2]), .seg_d(HEX4[3]),
        .seg_e(HEX4[4]), .seg_f(HEX4[5]), .seg_g(HEX4[6])
    );
    
    // Display dezenas de garrafas (HEX5)
    Decodificador7Seg dec_garrafas_dez (
        .entrada_bcd(garrafas_dez),
        .seg_a(HEX5[0]), .seg_b(HEX5[1]), .seg_c(HEX5[2]), .seg_d(HEX5[3]),
        .seg_e(HEX5[4]), .seg_f(HEX5[5]), .seg_g(HEX5[6])
    );
    
    // Atribuição dos LEDs para monitoramento
    assign LEDR[0] = ALARME;               // Alarme de falta de rolha
    assign LEDR[1] = M;                    // Motor ligado
    assign LEDR[2] = EV;                   // Válvula de enchimento aberta
    assign LEDR[3] = VE;                   // Vedação ativa
    assign LEDR[4] = DSC;                  // Descarte de garrafa
    assign LEDR[5] = DISP;                 // Dispensador ativo
    assign LEDR[6] = enable_enchimento;    // Estado de enchimento
    assign LEDR[7] = enable_vedacao;       // Estado de vedação
    assign LEDR[8] = enable_inspecao;      // Estado de inspeção
    assign LEDR[9] = rv;                   // Reservatório vazio

endmodule
