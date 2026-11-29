module EXMEM_STAGE(
    input clk,
    input reset,

    // Resultados de ejecución
    input [31:0] alu_result,
    input zero,
    input [31:0] branch_target,
    input [31:0] write_data,
    input [4:0] dest_reg,

    // Señales de control MEM
    input Branch,
    input MemRead,
    input MemWrite,

    // Señales de control WB
    input RegWrite,
    input MemToReg,

    // Salidas
    output reg [31:0] EXMEM_ALU,
    output reg EXMEM_Zero,
    output reg [31:0] EXMEM_BRANCH,
    output reg [31:0] EXMEM_WriteData,
    output reg [4:0] EXMEM_DestReg,

    output reg EXMEM_Branch,
    output reg EXMEM_MemRead,
    output reg EXMEM_MemWrite,

    output reg EXMEM_RegWrite,
    output reg EXMEM_MemToReg
);

    always @(posedge clk) begin
        if (reset) begin
            EXMEM_ALU <= 0;
            EXMEM_Zero <= 0;
            EXMEM_BRANCH <= 0;
            EXMEM_WriteData <= 0;
            EXMEM_DestReg <= 0;

            EXMEM_Branch <= 0;
            EXMEM_MemRead <= 0;
            EXMEM_MemWrite <= 0;

            EXMEM_RegWrite <= 0;
            EXMEM_MemToReg <= 0;
        end
        else begin
            EXMEM_ALU <= alu_result;
            EXMEM_Zero <= zero;
            EXMEM_BRANCH <= branch_target;
            EXMEM_WriteData <= write_data;
            EXMEM_DestReg <= dest_reg;

            EXMEM_Branch <= Branch;
            EXMEM_MemRead <= MemRead;
            EXMEM_MemWrite <= MemWrite;

            EXMEM_RegWrite <= RegWrite;
            EXMEM_MemToReg <= MemToReg;
        end
    end

endmodule