// Contador de garrafas com saída de carry
module Contador12G (
    input wire clk,      // Clock do sistema
    input wire rst,      // Reset assíncrono
    input wire inc,      // Sinal de incremento
    output reg [3:0] q,  // Contagem atual
    output reg carry     // Sinal de carry
);

    // Registro para o próximo valor da contagem
    reg [3:0] next_q;
    
    // Lógica combinacional para determinar próximo estado
    always @(*) begin
        carry = 0;  // Inicializa carry como 0
        
        if (!inc) begin
            // Se não há incremento, mantém contagem atual
            next_q = q;
        end else begin
            // Verifica se atingiu 11 (último valor antes de reiniciar)
            if (q == 4'd11) begin
                next_q = 4'd0;  // Reinicia contagem
                carry = 1;      // Gera sinal de carry (dúzia completa)
            end else begin
                next_q = q + 1;  // Incrementa normalmente
            end
        end
    end
    
    // Atualização síncrona do contador
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // Reset assíncrono - zera contagem
            q <= 4'd0;
        end else begin
            // Atualiza contagem com próximo valor
            q <= next_q;
        end
    end

endmodule