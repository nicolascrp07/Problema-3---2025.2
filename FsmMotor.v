// Máquina de estados para controle de motor
module FsmMotor (
    input clk,               // Clock do sistema
    input reset,             // Reset assíncrono
    input ENABLE_ENCHIMENTO, // Habilitação do modo de enchimento
    input RV,                // Sinal de reservatório vazio
    input EV,                // Sensor enchimento
    
    output M                 // Saída do motor
);

    // Registradores para estado atual e próximo estado
    reg [1:0] state, nextstate;
    
    // Definição dos estados
    parameter PARADO = 2'b00;   // Motor desligado
    parameter ANDANDO = 2'b01;  // Motor ligado

    // Atualização do estado - sensível a clock e reset
    always @(posedge clk, posedge reset) begin
        if (reset) 
            state <= PARADO;     // Reset força estado inicial
        else 
            state <= nextstate;  // Transição normal de estado
    end

    // Lógica combinacional para determinar próximo estado
    always @(*) begin
        case (state)
            // Estado PARADO: aguarda condições para iniciar
            PARADO: begin
                // Inicia motor apenas se:
                // - Reservatório NÃO vazio (!RV)
                // - Sensor enchimento NÃO ativado (!EV)  
                // - Enchimento habilitado (ENABLE_ENCHIMENTO)
                if (!RV && !EV && ENABLE_ENCHIMENTO)
                    nextstate = ANDANDO;
                else
                    nextstate = PARADO;  // Permanece parado
            end
            
            // Estado ANDANDO: motor em operação
            ANDANDO: begin
                // Para o motor:
                // - Sensor enchimento ativado (EV)
                // - Reservatório vazio (RV)
                // - Enchimento desabilitado (!ENABLE_ENCHIMENTO)
                if (EV || RV || !ENABLE_ENCHIMENTO)
                    nextstate = PARADO;
                else
                    nextstate = ANDANDO;  // Continua operando
            end
            
            // Caso padrão
            default: nextstate = PARADO;
        endcase
    end

    // Saída do motor: ativa apenas no estado ANDANDO
    assign M = (state == ANDANDO);

endmodule