// Máquina de estados do dispensador com reposição automática
module FsmDispensador (
    input clk,              // Clock do sistema
    input reset,            // Reset assíncrono
    input nivel_baixo,      // Sinal de nível baixo no dispensador
    input estoque_ok,       // Indica estoque suficiente para reposição
    
    output cmd_recarregar,  // Comando para recarregar o dispensador
    output DISP             // Indicador de dispensador ativo
);

    // Registradores de estado
    reg [1:0] state, nextstate;
    
    // Estados do dispensador
    parameter IDLE = 2'b00;         // Estado ocioso
    parameter RECARREGANDO = 2'b01; // Estado ativo de recarga

    // Atualização do estado síncrono
    always @(posedge clk, posedge reset) begin
        if (reset)
            state <= IDLE;          // Reset retorna ao estado inicial
        else
            state <= nextstate;     // Transição para próximo estado
    end

    // Lógica de transição de estados
    always @(*) begin
        case (state)
            IDLE: begin
                // Transição para recarga quando nível baixo no dispensador e estoque suficiente para reposição
                if (nivel_baixo && estoque_ok)
                    nextstate = RECARREGANDO;  // Inicia recarga
                else
                    nextstate = IDLE;          // Permanece ocioso
            end
            
            RECARREGANDO: begin
                // Dura apenas UM ciclo de clock
                // Retorna automaticamente para IDLE no próximo ciclo
                nextstate = IDLE;
            end
            
            default: nextstate = IDLE;  // Estado inválido retorna a IDLE
        endcase
    end

    // Saídas ativas apenas durante o estado RECARREGANDO
    assign cmd_recarregar = (state == RECARREGANDO);  // Pulso de recarga
    assign DISP = (state == RECARREGANDO);            // Dispensador ativo

endmodule