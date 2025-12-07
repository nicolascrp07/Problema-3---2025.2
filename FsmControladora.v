// Controladora principal - gerencia a sequência de operações do sistema
module FsmControladora (
    input clk,              // Clock do sistema
    input reset,            // Reset assíncrono
    input START,            // Inicia o ciclo de operações
    input FIM_ENCHIMENTO,   // Sinal de término do enchimento
    input FIM_VEDACAO,      // Sinal de término da vedação
    input FIM_INSPECAO,     // Sinal de término da inspeção
    
    output ENABLE_ENCHIMENTO,  // Habilita a fase de enchimento
    output ENABLE_VEDACAO,     // Habilita a fase de vedação
    output ENABLE_INSPECAO     // Habilita a fase de inspeção
);

    // Registradores para estado atual e próximo
    reg [1:0] state, nextstate;
    
    // Estados da sequência de operações
    parameter IDLE = 2'b00;       // Estado de espera
    parameter ENCHIMENTO = 2'b01; // Fase de enchimento da garrafa
    parameter VEDACAO = 2'b10;    // Fase de vedação da garrafa
    parameter INSPECAO = 2'b11;   // Fase de inspeção da garrafa
    
    // Atualização do estado síncrono
    always @(posedge clk, posedge reset) begin
        if (reset)
            state <= IDLE;          // Reset retorna ao estado inicial
        else
            state <= nextstate;     // Transição normal de estado
    end
    
    // Lógica de transição de estados
    always @(*) begin
        case (state)
            IDLE: begin
                // Aguarda sinal START para iniciar sequência
                if (START)
                    nextstate = ENCHIMENTO;  // Inicia com enchimento
                else
                    nextstate = IDLE;        // Permanece aguardando
            end
            
            ENCHIMENTO: begin
                // Avança quando enchimento estiver completo
                if (FIM_ENCHIMENTO)
                    nextstate = VEDACAO;     // Próximo: vedação
                else
                    nextstate = ENCHIMENTO;  // Continua enchendo
            end
            
            VEDACAO: begin
                // Avança quando vedação estiver completa
                if (FIM_VEDACAO)
                    nextstate = INSPECAO;    // Próximo: inspeção
                else
                    nextstate = VEDACAO;     // Continua vedando
            end
            
            INSPECAO: begin
                // Após inspeção, retorna ao enchimento para próxima garrafa
                if (FIM_INSPECAO)
                    nextstate = ENCHIMENTO;  // Reinicia ciclo
                else
                    nextstate = INSPECAO;    // Continua inspecionando
            end
            
            default: nextstate = IDLE;       // Estado inválido -> retorna ao inicial
        endcase
    end
    
    // Ativa cada sinal de habilitação apenas no respectivo estado
    assign ENABLE_ENCHIMENTO = (state == ENCHIMENTO);
    assign ENABLE_VEDACAO = (state == VEDACAO);
    assign ENABLE_INSPECAO = (state == INSPECAO);

endmodule