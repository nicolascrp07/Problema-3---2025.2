// Gerenciador de estoque de rolhas com dispensa automática
module GerenciadorRolhas (
    input clk,                  // Clock do sistema
    input reset,                // Reset assíncrono
    input START,                // Inicio do sistema
    input DEC_ROLHA,            // Sinal para decrementar uma rolha
    input ADD_ROLHA_MANUAL,     // Adição manual de uma rolha
    
    output [4:0] rolhas_disp,   // Quantidade atual no dispensador
    output [7:0] estoque_disp,  // Quantidade total em estoque
    output DISP,                // Sinal de dispensador ativo
    output RV                   // Reservatório vazio
);

    // Sinais internos de controle
    wire load;                     // Sinal para carregar valores iniciais
    wire inc_rolhas;               // Incrementa uma rolha
    wire dec_rolhas;               // Decrementa uma rolha
    wire add_15_rolhas;            // Adiciona 15 rolhas ao dispensador (reposição)
    wire dec_15_estoque;           // Remove 15 rolhas do estoque (reposição)
    wire nivel_baixo;              // Sinaliza nível baixo no dispensador (≤5)
    wire estoque_ok;               // Estoque tem pelo menos 15 rolhas
    wire cmd_recarregar;           // Comando para recarregar o dispensador
    
    // Registro para armazenar sinal de START
    reg start_reg;
    
    // Controle do sinal de START - mantém ativo até a carga inicial
    always @(posedge clk, posedge reset) begin
        if (reset)
            start_reg <= 1'b0;            // Reset limpa o registro
        else if (START)
            start_reg <= 1'b1;            // START ativa o registro
        else if (load)
            start_reg <= 1'b0;            // Carga inicial concluída, desativa
    end
    
    // Atribuição de sinais internos
    assign load = start_reg;                       // Carga ocorre quando start_reg está ativo
    assign nivel_baixo = (rolhas_disp <= 5'd5);    // Nível baixo: 5 ou menos rolhas
    assign estoque_ok = (estoque_disp >= 8'd15);   // Estoque suficiente para reposição
    assign RV = (rolhas_disp == 5'd0);             // Reservatório vazio quando contagem é zero
    
    // Lógica de incremento/decremento com prioridade
    assign dec_rolhas = DEC_ROLHA && !cmd_recarregar;
    assign inc_rolhas = ADD_ROLHA_MANUAL && !cmd_recarregar && !DEC_ROLHA;
    
    // Instância do contador principal de rolhas
    ContadorRolhas contador (
        .clk(clk),
        .reset(reset),
        .load(load),                    // Carrega valores iniciais
        .valor_rolhas(5'd15),      // Valor inicial do dispensador: 15 rolhas
        .valor_estoque(8'd225),    // Valor inicial do estoque: 225 rolhas
        .inc_rolhas(inc_rolhas),        // Incremento manual de uma rolha
        .dec_rolhas(dec_rolhas),        // Decremento por uso de uma rolha
        .add_15_rolhas(cmd_recarregar), // Recarrega 15 rolhas no dispensador
        .dec_15_estoque(cmd_recarregar), // Remove 15 rolhas do estoque
        .rolhas(rolhas_disp),           // Saída: contagem do dispensador
        .estoque(estoque_disp)          // Saída: contagem do estoque
    );
    
    // Instância da máquina de estados do dispensador
    // Controla a reposição automática quando o nível está baixo
    FsmDispensador fsm_disp (
        .clk(clk),
        .reset(reset),
        .nivel_baixo(nivel_baixo),     // Nível baixo no dispensador
        .estoque_ok(estoque_ok),       // Estoque suficiente para reposição
        .cmd_recarregar(cmd_recarregar), // Comando para recarregar
        .DISP(DISP)                    // Dispensador ativo
    );
    
endmodule