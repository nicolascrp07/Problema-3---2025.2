// Divisor de frequência em cascata - divide o clock por 2^24
module DivisorFrequencia(
    input C,   // Clock de entrada 
    input R,   // Reset assíncrono 
    output L   // Clock de saída 
);

    // Sinais de conexão entre os 24 flip-flops em cascata
    wire q0, q1, q2, q3, q4, q5, q6, q7, q8, q9, q10, q11;
    wire q12, q13, q14, q15, q16, q17, q18, q19, q20, q21, q22, q23;
    
    // Cadeia de flip-flops em configuração toggle (divisor por 2)
    FlipFlopD FF0 ( .clk(C),   .reset(R), .q(q0),  .d(~q0));  
    FlipFlopD FF1 ( .clk(q0),  .reset(R), .q(q1),  .d(~q1));  
    FlipFlopD FF2 ( .clk(q1),  .reset(R), .q(q2),  .d(~q2));  
    FlipFlopD FF3 ( .clk(q2),  .reset(R), .q(q3),  .d(~q3)); 
    FlipFlopD FF4 ( .clk(q3),  .reset(R), .q(q4),  .d(~q4));  
    FlipFlopD FF5 ( .clk(q4),  .reset(R), .q(q5),  .d(~q5));  
    FlipFlopD FF6 ( .clk(q5),  .reset(R), .q(q6),  .d(~q6));  
    FlipFlopD FF7 ( .clk(q6),  .reset(R), .q(q7),  .d(~q7)); 
    FlipFlopD FF8 ( .clk(q7),  .reset(R), .q(q8),  .d(~q8));  
    FlipFlopD FF9 ( .clk(q8),  .reset(R), .q(q9),  .d(~q9));  
    FlipFlopD FF10( .clk(q9),  .reset(R), .q(q10), .d(~q10)); 
    FlipFlopD FF11( .clk(q10), .reset(R), .q(q11), .d(~q11)); 
    FlipFlopD FF12( .clk(q11), .reset(R), .q(q12), .d(~q12)); 
    FlipFlopD FF13( .clk(q12), .reset(R), .q(q13), .d(~q13)); 
    FlipFlopD FF14( .clk(q13), .reset(R), .q(q14), .d(~q14)); 
    FlipFlopD FF15( .clk(q14), .reset(R), .q(q15), .d(~q15)); 
    FlipFlopD FF16( .clk(q15), .reset(R), .q(q16), .d(~q16)); 
    FlipFlopD FF17( .clk(q16), .reset(R), .q(q17), .d(~q17)); 
    FlipFlopD FF18( .clk(q17), .reset(R), .q(q18), .d(~q18)); 
    FlipFlopD FF19( .clk(q18), .reset(R), .q(q19), .d(~q19)); 
    FlipFlopD FF20( .clk(q19), .reset(R), .q(q20), .d(~q20)); 
    FlipFlopD FF21( .clk(q20), .reset(R), .q(q21), .d(~q21)); 
    FlipFlopD FF22( .clk(q21), .reset(R), .q(q22), .d(~q22)); 
    FlipFlopD FF23( .clk(q22), .reset(R), .q(q23), .d(~q23));
    
    // Saída: clock dividido
    or ORF (L, q23, 1'b0);
    
endmodule