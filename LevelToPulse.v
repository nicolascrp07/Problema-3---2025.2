// Conversor de nível para pulso
module LevelToPulse (
    input wire Clock,   // Sinal de clock do sistema
    input wire Reset,   // Reset assíncrono
    input wire Level,   // Sinal de entrada em nível
    output wire Pulse   // Pulso de saída
);

    // Registradores para o circuito de detecção de borda
    reg Q1;  
    reg Q0; 
	 
    
    // Sinais de entrada dos flip-flops
    wire D1;  
    wire D0;  

    assign D1 = Level & Q0;  // Segundo estágio: AND entre entrada atual e valor anterior
    assign D0 = Level;       // Primeiro estágio: simplesmente repassa a entrada

    // Atualização dos flip-flops (estado atual)
    always @(posedge Clock or posedge Reset) begin
        if (Reset) begin
            // Reset assíncrono - limpa ambos os registradores
            Q1 <= 1'b0;
            Q0 <= 1'b0;
        end else begin
            Q1 <= D1;  // Armazena o AND da entrada atual com o valor anterior
            Q0 <= D0;  // Armazena a entrada atual (atrasada por um ciclo)
        end
    end

    // Geração do pulso: detecta quando Q0 é 1 e Q1 é 0
    // Isso ocorre apenas por UM ciclo quando Level sobe de 0 para 1
    assign Pulse = (~Q1) & Q0;

endmodule