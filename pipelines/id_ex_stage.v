module IDEX_STAGE(
    input clk,
    input reset,

    // Datos
    input [31:0] pc_plus4,
    input [31:0] read_data1,
    input [31:0] read_data2,
    input [31:0] immediate,

    // Campos de instrucción
    input [4:0] rs,
    input [4:0] rt,
    input [4:0] rd,
    input [5:0] funct,

    // Señales de control EX
    input RegDst,
    input ALUSrc,
    input [1:0] ALUOp,

    // Señales de control MEM
    input Branch,
    input MemRead,
    input MemWrite,

    // Señales de control WB
    input RegWrite,
    input MemToReg,

    // Salidas de datos
    output reg [31:0] IDEX_PC,
    output reg [31:0] IDEX_RD1,
    output reg [31:0] IDEX_RD2,
    output reg [31:0] IDEX_IMM,

    // Salidas de campos
    output reg [4:0] IDEX_RS,
    output reg [4:0] IDEX_RT,
    output reg [4:0] IDEX_RD,
    output reg [5:0] IDEX_FUNCT,

    // Salidas de control EX
    output reg IDEX_RegDst,
    output reg IDEX_ALUSrc,
    output reg [1:0] IDEX_ALUOp,

    // Salidas de control MEM
    output reg IDEX_Branch,
    output reg IDEX_MemRead,
    output reg IDEX_MemWrite,

    // Salidas de control WB
    output reg IDEX_RegWrite,
    output reg IDEX_MemToReg
);

    always @(posedge clk) begin
        if (reset) begin
            IDEX_PC <= 0;
            IDEX_RD1 <= 0;
            IDEX_RD2 <= 0;
            IDEX_IMM <= 0;

            IDEX_RS <= 0;
            IDEX_RT <= 0;
            IDEX_RD <= 0;
            IDEX_FUNCT <= 0;

            IDEX_RegDst <= 0;
            IDEX_ALUSrc <= 0;
            IDEX_ALUOp <= 0;

            IDEX_Branch <= 0;
            IDEX_MemRead <= 0;
            IDEX_MemWrite <= 0;

            IDEX_RegWrite <= 0;
            IDEX_MemToReg <= 0;
        end
        else begin
            IDEX_PC <= pc_plus4;
            IDEX_RD1 <= read_data1;
            IDEX_RD2 <= read_data2;
            IDEX_IMM <= immediate;

            IDEX_RS <= rs;
            IDEX_RT <= rt;
            IDEX_RD <= rd;
            IDEX_FUNCT <= funct;

            IDEX_RegDst <= RegDst;
            IDEX_ALUSrc <= ALUSrc;
            IDEX_ALUOp <= ALUOp;

            IDEX_Branch <= Branch;
            IDEX_MemRead <= MemRead;
            IDEX_MemWrite <= MemWrite;

            IDEX_RegWrite <= RegWrite;
            IDEX_MemToReg <= MemToReg;
        end
    end

endmodule