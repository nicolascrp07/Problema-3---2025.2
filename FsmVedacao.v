// Máquina de estados de vedação com detecção de rolha
module FsmVedacao (
    input clk,              // Clock do sistema
    input reset,            // Reset assíncrono
    input ENABLE_VEDACAO,   // Habilita o processo de vedação
    input RV,               // Sinal de reservatório vazio
    
    output VE,              // Válvula de vedação
    output DEC_ROLHA,       // Sinal de decremento de rolha
    output ALARME,          // Alarme de falta de rolha
    output FIM_VEDACAO      // Indicador de conclusão da vedação
);

    // Registradores de estado
    reg [1:0] state, nextstate;
    reg dec_flag;           // Flag para pulso de decremento
    reg vedacao_completa;   // Flag de vedação concluída

    // Estados da máquina
    parameter INATIVO = 2'b00;      // Sistema desativado
    parameter VERIFICANDO = 2'b01;  // Verificando presença de rolha
    parameter VEDANDO = 2'b10;      // Processo de vedação ativo
    parameter SEM_ROLHA = 2'b11;    // Estado de alarme

    // Lógica de transição de estados
    always @(posedge clk, posedge reset) begin
        if (reset) 
            state <= INATIVO;       // Reset retorna ao estado inicial
        else 
            state <= nextstate;     // Atualiza estado
    end

    // Controle do pulso de decremento de rolha
    // Gera um pulso (1 ciclo) na transição para VEDANDO
    always @(posedge clk, posedge reset) begin
        if (reset) 
            dec_flag <= 1'b0;
        else if (state != VEDANDO && nextstate == VEDANDO) 
            dec_flag <= 1'b1;       // Ativa flag ao entrar em VEDANDO
        else 
            dec_flag <= 1'b0;       // Desativa após um ciclo
    end

    // Controle da flag de vedação completa
    // Mantém em 1 após entrar no estado VEDANDO até reset ou INATIVO
    always @(posedge clk, posedge reset) begin
        if (reset) 
            vedacao_completa <= 1'b0;
        else if (state == INATIVO)
            vedacao_completa <= 1'b0;  // Reset ao voltar para INATIVO
        else if (state == VEDANDO)
            vedacao_completa <= 1'b1;  // Ativa quando em VEDANDO
    end

    // Lógica combinacional para próximo estado
    always @(*) begin
        case (state)
            INATIVO: begin
                // Aguarda habilitação para iniciar
                if (ENABLE_VEDACAO) 
                    nextstate = VERIFICANDO;
                else 
                    nextstate = INATIVO;
            end
            
            VERIFICANDO: begin
                // Verifica se há rolha disponível
                if (RV) 
                    nextstate = SEM_ROLHA;  // Falta rolha - alarme
                else 
                    nextstate = VEDANDO;    // Rolha presente - inicia vedação
            end
            
            VEDANDO: begin
                // Permanece vedando até desabilitação
                if (!ENABLE_VEDACAO) 
                    nextstate = INATIVO;
                else 
                    nextstate = VEDANDO;
            end
            
            SEM_ROLHA: begin
                // Estado de alarme - aguarda correção
                if (!ENABLE_VEDACAO) 
                    nextstate = INATIVO;          // Desabilitação cancela
                else if (!RV) 
                    nextstate = VERIFICANDO;      // Rolha reposta - verifica
                else 
                    nextstate = SEM_ROLHA;        // Continua sem rolha
            end
            
            default: nextstate = INATIVO;
        endcase
    end

    // Atribuição das saídas
    assign VE = (state == VEDANDO);            // Ativa válvula no estado VEDANDO
    assign DEC_ROLHA = dec_flag;               // Pulso ao iniciar vedação
    assign ALARME = (state == SEM_ROLHA);      // Alarme quando sem rolha
    assign FIM_VEDACAO = vedacao_completa;     // Sinaliza vedação concluída

endmodule