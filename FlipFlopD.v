// Flip-flop tipo D com reset assíncrono
module FlipFlopD (
    input clk,      // Clock do sistema
    input reset,    // Reset assíncrono
    input d,        // Entrada de dados
    output reg q    // Saída registrada
);

    // Lógica do flip-flop: sensível a borda de subida do clock e reset
    always @(posedge clk or posedge reset) begin
        // Reset tem prioridade - zera a saída quando ativo
        if (reset)
            q <= 1'b0;
        // Na borda de subida do clock, captura o valor da entrada
        else
            q <= d;
    end

endmodule