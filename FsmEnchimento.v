// Máquina de estados de enchimento
module FsmEnchimento (
    input clk,                  // Clock do sistema
    input reset,                // Reset assíncrono
    input ENABLE_ENCHIMENTO,    // Habilitação do processo de enchimento
    input SG,                   // Sensor garrafa
    input SN,                   // Sensor nível
    
    output EV,                  // Válvula de enchimento 
    output FIM_ENCHIMENTO       // Indicador de conclusão
);

    // Registradores para estado atual e próximo
    reg [1:0] state, nextstate;
    
    // Estados da máquina de estados
    parameter INATIVO = 2'b00;     // Sistema desativado
    parameter AGUARDANDO = 2'b01;  // Aguardando garrafa
    parameter ENCHENDO = 2'b10;    // Enchendo ativamente
    parameter COMPLETO = 2'b11;    // Enchimento finalizado

    // Atualização de estado síncrono
    always @(posedge clk, posedge reset) begin
        if (reset) 
            state <= INATIVO;      // Reset retorna ao estado inicial
        else 
            state <= nextstate;    // Transição normal
    end

    // Lógica de transição de estados
    always @(*) begin
        case (state)
            INATIVO: begin
                // Aguarda habilitação para iniciar processo
                if (ENABLE_ENCHIMENTO) 
                    nextstate = AGUARDANDO;  // Inicia sequência
                else 
                    nextstate = INATIVO;     // Permanece inativo
            end
            
            AGUARDANDO: begin
                // Aguarda sinal de garrafa
                if (SG) 
                    nextstate = ENCHENDO;    // Garrafa OK, começa enchimento
                else 
                    nextstate = AGUARDANDO;  // Continua aguardando
            end
            
            ENCHENDO: begin
                // Enche até detectar nível máximo
                if (SN) 
                    nextstate = COMPLETO;    // Nível atingido, completa
                else 
                    nextstate = ENCHENDO;    // Continua enchendo
            end
            
            COMPLETO: begin
                // Aguarda desabilitação para reiniciar
                if (!ENABLE_ENCHIMENTO) 
                    nextstate = INATIVO;     // Processo desabilitado, retorna
                else 
                    nextstate = COMPLETO;    // Mantém estado completo
            end
            
            default: nextstate = INATIVO;    // Estado inválido retorna ao início
        endcase
    end

    // Saídas baseadas no estado atual
    assign EV = (state == ENCHENDO);          // Abre válvula apenas no estado ENCHENDO
    assign FIM_ENCHIMENTO = (state == COMPLETO); // Sinaliza término no estado COMPLETO

endmodule