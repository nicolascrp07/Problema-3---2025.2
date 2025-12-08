// Máquina de estados de inspeção de garrafas com decisão de aprovação/descarte
module FsmInspecao (
    input clk,              // Clock do sistema
    input reset,            // Reset assíncrono
    input ENABLE_INSPECAO,  // Habilita o processo de inspeção
    input APROVADO,         // Sinal de garrafa aprovada pelo sensor
    input DESCARTE,         // Sinal de garrafa descartada pelo sensor
    
    output GARRAFA_OK,      // Indicador de garrafa aprovada (nível estável)
    output DSC,             // Flag de descarte (nível estável)
    output SC_PULSE,        // Pulso de sincronização para contadores
    output FIM_INSPECAO     // Sinaliza término da inspeção
);
    // Registradores de estado
    reg [1:0] state, nextstate;
    
    // Definição dos estados
    parameter INATIVO = 2'b00;        // Sistema desabilitado, aguardando habilitação
    parameter AGUARDANDO = 2'b01;     // Monitorando sensores de qualidade
    parameter APROVADO_ST = 2'b10;    // Garrafa aprovada, mantém resultado
    parameter DESCARTADO = 2'b11;     // Garrafa descartada, mantém resultado
    
    // Reset assíncrono retorna imediatamente para INATIVO
    always @(posedge clk, posedge reset) begin
        if (reset)
            state <= INATIVO;
        else
            state <= nextstate;
    end
    
    // Determina próximo estado baseado no estado atual e entradas
    always @(*) begin
        case (state)
            // Aguarda habilitação do processo
            INATIVO: begin
                if (ENABLE_INSPECAO)
                    nextstate = AGUARDANDO;  // Inicia inspeção
                else
                    nextstate = INATIVO;     // Permanece em espera
            end
            
            // Transita para estado correspondente à decisão tomada
            AGUARDANDO: begin
                if (APROVADO)
                    nextstate = APROVADO_ST;     // Sensor aprovou garrafa
                else if (DESCARTE)
                    nextstate = DESCARTADO;      // Sensor reprovou garrafa
                else
                    nextstate = AGUARDANDO;      // Continua aguardando decisão
            end
            
            // Mantém este estado até controladora desabilitar
            APROVADO_ST: begin
                if (!ENABLE_INSPECAO)
                    nextstate = INATIVO;         // Retorna para iniciar novo ciclo
                else
                    nextstate = APROVADO_ST;     // Mantém estado e saídas estáveis
            end
            
            // Mantém este estado até controladora desabilitar
            DESCARTADO: begin
                if (!ENABLE_INSPECAO)
                    nextstate = INATIVO;         // Retorna para iniciar novo ciclo
                else
                    nextstate = DESCARTADO;      // Mantém estado e saídas estáveis
            end
            
            // Estado padrão: retorna para INATIVO em caso de erro
            default: nextstate = INATIVO;
        endcase
    end
    
    
    // Indica que garrafa foi aprovada
    // Ativo apenas quando no estado APROVADO_ST
    assign GARRAFA_OK = (state == APROVADO_ST);
    // Ativo apenas quando no estado DESCARTADO
    assign DSC = (state == DESCARTADO);
    // Ativo quando qualquer decisão foi tomada (aprovado OU descartado)
    assign SC_PULSE = (state == APROVADO_ST) || (state == DESCARTADO);
    // Ativo quando qualquer decisão foi tomada e mantida
    assign FIM_INSPECAO = (state == APROVADO_ST) || (state == DESCARTADO);
    
endmodule
