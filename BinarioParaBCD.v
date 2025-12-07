// Conversor binário para BCD usando algoritmo Double Dabble
module BinarioParaBCD(
    input  [7:0] binario,         // Entrada binária de 8 bits
    output [3:0] bcd_dezenas,     // Dígito das dezenas em BCD
    output [3:0] bcd_unidades     // Dígito das unidades em BCD
);
    // Sinais internos para os estágios do algoritmo
    wire [11:0] estagio0, estagio1, estagio2, estagio3, estagio4, estagio5, estagio6, estagio7, estagio8;
    wire [11:0] estagio_ajustado0, estagio_ajustado1, estagio_ajustado2, estagio_ajustado3;
    wire [11:0] estagio_ajustado4, estagio_ajustado5, estagio_ajustado6, estagio_ajustado7;
    
    // Inicializa o estágio 0 com zeros
    ConcatenaInicial inicializador (estagio0);
    
    // 8 estágios do algoritmo Double Dabble (um para cada bit da entrada)
    // Cada estágio: ajusta dígitos >=5, desloca e concatena próximo bit
 
    // Estágio 1 (bit 7)
    SomaMais3 Ajuste_Dezena_E1(estagio_ajustado0[7:4], estagio0[7:4]);
    SomaMais3 Ajuste_Unidade_E1(estagio_ajustado0[3:0], estagio0[3:0]);
    DeslocaConcatena Desloca_E1(estagio1, estagio_ajustado0, binario[7]);
    
    // Estágio 2 (bit 6)
    SomaMais3 Ajuste_Dezena_E2(estagio_ajustado1[7:4], estagio1[7:4]);
    SomaMais3 Ajuste_Unidade_E2(estagio_ajustado1[3:0], estagio1[3:0]);
    DeslocaConcatena Desloca_E2(estagio2, estagio_ajustado1, binario[6]);
    
    // Estágio 3 (bit 5)
    SomaMais3 Ajuste_Dezena_E3(estagio_ajustado2[7:4], estagio2[7:4]);
    SomaMais3 Ajuste_Unidade_E3(estagio_ajustado2[3:0], estagio2[3:0]);
    DeslocaConcatena Desloca_E3(estagio3, estagio_ajustado2, binario[5]);
    
    // Estágio 4 (bit 4)
    SomaMais3 Ajuste_Dezena_E4(estagio_ajustado3[7:4], estagio3[7:4]);
    SomaMais3 Ajuste_Unidade_E4(estagio_ajustado3[3:0], estagio3[3:0]);
    DeslocaConcatena Desloca_E4(estagio4, estagio_ajustado3, binario[4]);
    
    // Estágio 5 (bit 3)
    SomaMais3 Ajuste_Dezena_E5(estagio_ajustado4[7:4], estagio4[7:4]);
    SomaMais3 Ajuste_Unidade_E5(estagio_ajustado4[3:0], estagio4[3:0]);
    DeslocaConcatena Desloca_E5(estagio5, estagio_ajustado4, binario[3]);
    
    // Estágio 6 (bit 2)
    SomaMais3 Ajuste_Dezena_E6(estagio_ajustado5[7:4], estagio5[7:4]);
    SomaMais3 Ajuste_Unidade_E6(estagio_ajustado5[3:0], estagio5[3:0]);
    DeslocaConcatena Desloca_E6(estagio6, estagio_ajustado5, binario[2]);
    
    // Estágio 7 (bit 1)
    SomaMais3 Ajuste_Dezena_E7(estagio_ajustado6[7:4], estagio6[7:4]);
    SomaMais3 Ajuste_Unidade_E7(estagio_ajustado6[3:0], estagio6[3:0]);
    DeslocaConcatena Desloca_E7(estagio7, estagio_ajustado6, binario[1]);
    
    // Estágio 8 (bit 0)
    SomaMais3 Ajuste_Dezena_E8(estagio_ajustado7[7:4], estagio7[7:4]);
    SomaMais3 Ajuste_Unidade_E8(estagio_ajustado7[3:0], estagio7[3:0]);
    DeslocaConcatena Desloca_E8(estagio8, estagio_ajustado7, binario[0]);
    
    // Extrai dígitos BCD do estágio final
    or out_d3(bcd_dezenas[3], estagio8[7], 1'b0);
    or out_d2(bcd_dezenas[2], estagio8[6], 1'b0);
    or out_d1(bcd_dezenas[1], estagio8[5], 1'b0);
    or out_d0(bcd_dezenas[0], estagio8[4], 1'b0);
    or out_u3(bcd_unidades[3], estagio8[3], 1'b0);
    or out_u2(bcd_unidades[2], estagio8[2], 1'b0);
    or out_u1(bcd_unidades[1], estagio8[1], 1'b0);
    or out_u0(bcd_unidades[0], estagio8[0], 1'b0);
endmodule

// Compara se valor de 4 bits é >=5 (para ajuste BCD)
module ComparadorMaiorIgual5 (
    output resultado,
    input  [3:0] entrada
);
    wire termo1, termo2;
    or  o1(termo1, entrada[1], entrada[0]);
    and a1(termo2, entrada[2], termo1);
    or  o_final(resultado, entrada[3], termo2);
endmodule

// Inicializa registrador com zeros
module ConcatenaInicial(
    output [11:0] Saida
);
    and A0 (Saida[0],  1'b0, 1'b0);
    and A1 (Saida[1],  1'b0, 1'b0);
    and A2 (Saida[2],  1'b0, 1'b0);
    and A3 (Saida[3],  1'b0, 1'b0);
    and A4 (Saida[4],  1'b0, 1'b0);
    and A5 (Saida[5],  1'b0, 1'b0);
    and A6 (Saida[6],  1'b0, 1'b0);
    and A7 (Saida[7],  1'b0, 1'b0);
    and A8 (Saida[8],  1'b0, 1'b0);
    and A9 (Saida[9],  1'b0, 1'b0);
    and A10(Saida[10], 1'b0, 1'b0);
    and A11(Saida[11], 1'b0, 1'b0);
endmodule

// Desloca bits e concatena novo bit (parte do algoritmo Double Dabble)
module DeslocaConcatena(
    output [11:0] Saida,
    input  [11:0] Ajustado,
    input         NovoBit
);
    or o11(Saida[11], Ajustado[10], 1'b0);
    or o10(Saida[10], Ajustado[9],  1'b0);
    or o9 (Saida[9],  Ajustado[8],  1'b0);
    or o8 (Saida[8],  Ajustado[7],  1'b0);
    or o7 (Saida[7],  Ajustado[6],  1'b0);
    or o6 (Saida[6],  Ajustado[5],  1'b0);
    or o5 (Saida[5],  Ajustado[4],  1'b0);
    or o4 (Saida[4],  Ajustado[3],  1'b0);
    or o3 (Saida[3],  Ajustado[2],  1'b0);
    or o2 (Saida[2],  Ajustado[1],  1'b0);
    or o1 (Saida[1],  Ajustado[0],  1'b0);
    or o0 (Saida[0],  NovoBit, 1'b0);
endmodule

// Soma 3 se dígito BCD >=5 (ajuste do algoritmo)
module SomaMais3(
    output [3:0] Saida,
    input  [3:0] Entrada
);
    wire maior_igual_5;
    wire [3:0] soma_com_3;
    wire vai_um;
    
    ComparadorMaiorIgual5 comparador(maior_igual_5, Entrada);
    Somador4Bits somador(.S(soma_com_3), .Cout(vai_um), .A(Entrada), .B(4'b0011), .Cin(1'b0));
    MUX2x1_4B mux(.S(Saida), .A(Entrada), .B(soma_com_3), .Sel(maior_igual_5));
endmodule

// Multiplexador 2x1 de 1 bit
module MUX2x1_1B(
    output S,
    input  A, B,
    input  Sel
);
    wire T1, T2, notS;

    not NotS(notS, Sel);
    and And0(T1, notS, A);
    and And1(T2, Sel, B);
    or  Or0(S, T1, T2);
endmodule

// Multiplexador 2x1 de 4 bits (4 instâncias de 1 bit)
module MUX2x1_4B(S, A, B, Sel);
    output [3:0] S;    
    input  [3:0] A, B; 
    input        Sel;  

    MUX2x1_1B m0(S[0], A[0], B[0], Sel);
    MUX2x1_1B m1(S[1], A[1], B[1], Sel);
    MUX2x1_1B m2(S[2], A[2], B[2], Sel);
    MUX2x1_1B m3(S[3], A[3], B[3], Sel);
endmodule

// Somador completo de 4 bits
module Somador4Bits(S, Cout, A, B, Cin);
    output [3:0] S;
    output       Cout;
    input  [3:0] A, B;
    input        Cin;
    
    wire c1, c2, c3;

    Somador1Bit s0(S[0], c1,   A[0], B[0], Cin); 
    Somador1Bit s1(S[1], c2,   A[1], B[1], c1);
    Somador1Bit s2(S[2], c3,   A[2], B[2], c2);
    Somador1Bit s3(S[3], Cout, A[3], B[3], c3); 
endmodule

// Somador completo de 1 bit
module Somador1Bit(S, Cout, A, B, Cin);
    input A, B;
    input Cin;

    output S;
    output Cout;

    wire T1, T2, T3;

    xor Xor0(T1, A, B);     
    and And0(T2, A, B);     
    and And1(T3, T1, Cin);  
    or Or0(Cout, T2, T3);   
    xor Xor1(S, T1, Cin);
endmodule