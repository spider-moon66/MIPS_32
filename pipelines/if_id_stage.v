//Instruction fetch-Instruction Decode
module IFID_STAGE(
    input clk,
    input reset,

    //el contador actual de pc
    input [31:0] pc_signal,
    //instruccion actual desde la memoria
    input [31:0] instruction,

    output reg [31:0] IFID_PC,
    output reg [31:0] IFID_INSTRUCTION
);

    /*Almacenamiento por cada ciclo de reloj, esta etapa permite que la siguiente etapa (ID-EX)
    tenga acceso a la siguiente instruccion y contador*/

    always @(posedge clk) begin
        if (reset) begin
            IFID_PC <= pc_signal;
            IFID_INSTRUCTION <= instruction;
        end
        else begin
            IFID_PC <= pc_signal;
            IFID_INSTRUCTION <= instruction;
        end
    end


endmodule