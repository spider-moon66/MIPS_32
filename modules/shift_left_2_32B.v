module SL2_32B(
    input [31:0] A,
    output [31:0] B
);
    //utilizando la formula de desplazamiento 2^n, donde n es el numero de desplazamientos
    //se puede implementar de distintas formas como utilizando el operador << 2 o concatenar {A, 2'b00}
    assign B = A << 2;

endmodule