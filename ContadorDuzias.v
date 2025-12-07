// Contador de dúzias
module ContadorDuzias (
    input wire clk,     // Clock do sistema
    input wire rst,     // Reset assíncrono
    input wire inc,     // Sinal de incremento
    output reg [3:0] q  // Contagem atual
);

    // Registro para o próximo valor da contagem
    reg [3:0] next_q;
    
    // Lógica combinacional para próximo estado
    always @(*) begin
        // Se não há incremento, mantém a contagem atual
        if (!inc) begin
            next_q = q;
        end else begin
            // Ao atingir 9, reinicia para 0
            if (q == 4'd9) begin
                next_q = 4'd0;
            end else begin
                // Incrementa normalmente
                next_q = q + 1;
            end
        end
    end
    
    // Atualização síncrona do contador
    always @(posedge clk or posedge rst) begin
        // Reset assíncrono tem prioridade
        if (rst) begin
            q <= 4'd0;  // Zera a contagem
        end else begin
            q <= next_q; // Atualiza com próximo valor
        end
    end

endmodule