// Máquina de estados de inspeção de garrafas com decisão de aprovação/descarte
module FsmInspecao (
    input clk,              // Clock do sistema
    input reset,            // Reset assíncrono
    input ENABLE_INSPECAO,  // Habilita o processo de inspeção
    input APROVADO,         // Sinal de garrafa aprovada
    input DESCARTE,         // Sinal de garrafa descartada
    
    output DSC,             // Flag de descarte
    output GARRAFA_OK,      // Indicador de garrafa aprovada
    output SC_PULSE,        // Pulso de decisão tomada
    output FIM_INSPECAO     // Indicador de término da inspeção
);

    // Registradores de estado
    reg [1:0] state, nextstate;
    // Registra a decisão final (1=aprovada, 0=descartada)
    reg decisao_aprovada;

    // Estados do processo de inspeção
    parameter INATIVO = 2'b00;        // Sistema desativado
    parameter AGUARDANDO = 2'b01;     // Aguardando resultado da inspeção
    parameter DECISAO_TOMADA = 2'b10; // Estado de transição para decisão
    parameter CONTANDO = 2'b11;       // Estado final (contagem/término)

    // Lógica de transição de estados
    always @(posedge clk, posedge reset) begin
        if (reset) 
            state <= INATIVO;          // Reset retorna ao estado inicial
        else 
            state <= nextstate;        // Atualiza estado normalmente
    end

    // Armazena o resultado quando no estado AGUARDANDO
    always @(posedge clk, posedge reset) begin
        if (reset) 
            decisao_aprovada <= 1'b0;  // Reset limpa decisão
        else if (state == AGUARDANDO) begin
            if (APROVADO) 
                decisao_aprovada <= 1'b1;  // Garrafa aprovada
            else if (DESCARTE) 
                decisao_aprovada <= 1'b0;  // Garrafa descartada
        end
    end

    // Lógica combinacional para próximo estado
    always @(*) begin
        case (state)
            INATIVO: begin
                // Inicia processo quando habilitado
                if (ENABLE_INSPECAO) 
                    nextstate = AGUARDANDO;
                else 
                    nextstate = INATIVO;
            end
            
            AGUARDANDO: begin
                // Transição ocorre quando qualquer decisão é recebida
                if (APROVADO || DESCARTE) 
                    nextstate = DECISAO_TOMADA;
                else 
                    nextstate = AGUARDANDO;
            end
            
            DECISAO_TOMADA: begin
                // Estado de transição - sempre vai para CONTANDO
                nextstate = CONTANDO;
            end
            
            CONTANDO: begin
                // Permanece no estado final até desabilitação
                if (!ENABLE_INSPECAO) 
                    nextstate = INATIVO;
                else 
                    nextstate = CONTANDO;
            end
            
            default: nextstate = INATIVO;
        endcase
    end

    // Atribuição das saídas
    assign DSC = (state == DECISAO_TOMADA) && !decisao_aprovada;  // Descarte apenas se decisão foi descarte
    assign GARRAFA_OK = decisao_aprovada;                         // Indicador de aprovação
    assign SC_PULSE = (state == DECISAO_TOMADA);                  // Pulso indicando que decisão foi tomada
    assign FIM_INSPECAO = (state == CONTANDO);                    // Sinal de término da inspeção

endmodule