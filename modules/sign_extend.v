module SIGN_EXTEND(
    input [15:0] in,
    output [31:0] out
);

    //Toma el bit más significativo del bus de entrada in (15) y lo replica 16 veces para rellenar el bus de 32 bits
    assign out = {{16{in[15]}}, in};

endmodule