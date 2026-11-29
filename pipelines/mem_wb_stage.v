module MEMWB_STAGE(
    input clk,
    input reset,

    // Datos
    input [31:0] memory_data,
    input [31:0] alu_result,
    input [4:0] dest_reg,

    // Control WB
    input RegWrite,
    input MemToReg,

    // Salidas
    output reg [31:0] MEMWB_MemData,
    output reg [31:0] MEMWB_ALU,
    output reg [4:0] MEMWB_DestReg,

    output reg MEMWB_RegWrite,
    output reg MEMWB_MemToReg
);

    always @(posedge clk) begin
        if (reset) begin
            MEMWB_MemData <= 0;
            MEMWB_ALU <= 0;
            MEMWB_DestReg <= 0;

            MEMWB_RegWrite <= 0;
            MEMWB_MemToReg <= 0;
        end
        else begin
            MEMWB_MemData <= memory_data;
            MEMWB_ALU <= alu_result;
            MEMWB_DestReg <= dest_reg;

            MEMWB_RegWrite <= RegWrite;
            MEMWB_MemToReg <= MemToReg;
        end
    end

endmodule