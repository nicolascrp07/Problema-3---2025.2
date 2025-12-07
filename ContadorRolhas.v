// Contador para gerenciar rolhas no dispensador e estoque total
module ContadorRolhas (
    input clk,                     // Clock do sistema
    input reset,                   // Reset assíncrono
    input load,                    // Sinal para carregar valores iniciais
    input [4:0] valor_rolhas,      // Valor inicial para contador de rolhas
    input [7:0] valor_estoque,     // Valor inicial para contador de estoque
    input inc_rolhas,              // Incrementa uma rolha no dispensador
    input dec_rolhas,              // Decrementa uma rolha do dispensador
    input add_15_rolhas,           // Adiciona 15 rolhas ao dispensador
    input dec_15_estoque,          // Remove 15 rolhas do estoque
    
    output reg [4:0] rolhas,       // Contagem atual no dispensador
    output reg [7:0] estoque       // Contagem total em estoque
);

    // Controle da contagem do dispensador
    always @(posedge clk, posedge reset) begin
        if (reset)
            rolhas <= 5'd0;                // Reset zera a contagem
        else if (load)
            rolhas <= valor_rolhas;   // Carga inicial
        else if (add_15_rolhas) begin
            // Adiciona 15 rolhas, mas não ultrapassa o limite de 20
            if (rolhas + 5'd15 > 5'd20)
                rolhas <= 5'd20;           // Satura no máximo de 20
            else
                rolhas <= rolhas + 5'd15;  // Adiciona 15 normalmente
        end
        else if (inc_rolhas && rolhas < 5'd20)
            rolhas <= rolhas + 5'd1;       // Incremento unitário (se não estiver cheio)
        else if (dec_rolhas && rolhas > 5'd0)
            rolhas <= rolhas - 5'd1;       // Decremento unitário (se não estiver vazio)
    end

    // Controle da contagem do estoque total
    always @(posedge clk, posedge reset) begin
        if (reset)
            estoque <= 8'd0;               // Reset zera o estoque
        else if (load)
            estoque <= valor_estoque; // Carga inicial
        else if (dec_15_estoque && estoque >= 8'd15)
            estoque <= estoque - 8'd15;    // Remove 15 do estoque (se houver suficiente)
    end

endmodule