module DTPI(
    input clk,
    input [31:0] instruction
);

    wire [5:0] opcode = instruction[31:26];
    wire [4:0] rs = instruction[25:21];
    wire [4:0] rt = instruction[20:16];
    //Constant or address
    wire [15:0] inm = instruction[15:0];

    //Control wires
    wire CU_OUT;
    wire CU_RegWrite;
	wire CU_RegDst;
	wire CU_Branch;
	wire CU_MemWrite;
	wire CU_MemRead; 
	wire CU_MemToReg;
	wire [1:0] CU_ALUOp; 
	wire CU_ALUSrc;

    //MUX 5B wires
    wire [4:0] MUX_REGDST_OUT;

    //ALU Control wires
    wire [3:0] ALU_CTRL_OUT;

    //Sign extend wires
    wire [31:0] SIGN_EXTEND_OUT;

    //MUX 32B wires
    wire [31:0] MUX_ALUSRC_OUT;
    wire [31:0] MUX_MEMTOREG_OUT;

    //Registers wires
    wire [31:0] DR1_W;
    //En este datapath no se utiliza la salida DR2, pero se deja para futuras implementaciones
    wire [31:0] DR2_W;

    //Alu wires
    wire [31:0] ALU_OUT;

    //Memory data wires
    wire [31:0] MEM_OUT;

    //Zero wire
    wire Zero;

    //Las salidas necesarias para el datapath I (inmediate) que incluye las instrucciones: lw, sw, beq, aritmeticas con inmediato
    Control_Unit control(
        .op(opcode),
        .MemWrite(CU_MemWrite),
        .RegWrite(CU_RegWrite),
        .MemRead(CU_MemRead),
        .MemToReg(CU_MemToReg),
        .ALUSrc(CU_ALUSrc),
        .ALUOp(CU_ALUOp),
        .RegDst(CU_RegDst),
        .Branch(CU_Branch)
    );

    MUX_BIN_5B mux_regDst(
        .Control_Signal(CU_RegDst),
        .data0(rt),
        //En este datapath se podria dejar en 0, ya que no se utiliza el campo rd, pero se deja para futuras implementaciones
        .data1(instruction[15:11]),
        .dataOut(MUX_REGDST_OUT)
    );

    Registers GP_Registers(
        .clk(clk),
        .AR1(rs),
        //En este datapath se podria dejar en 0, pero se deja para futuras implementaciones
        .AR2(rt),
        .AW(MUX_REGDST_OUT),
        .DW(MUX_MEMTOREG_OUT),
        .DR1(DR1_W),
        //En este datapath se podria dejar en 0, pero se deja para futuras implementaciones
        .DR2(DR2_W),
        .WE(CU_RegWrite)
    );

    ALU_CTRL alu_control(
        //Se conecta el campo funct de la instrucción pero en este datapath no se utiliza, ya que no se implementan instrucciones tipo R
        .funct(instruction[5:0]),
        //Para todas las instrucciones de tipo I, el ALUOp es 00 (suma) o 01 (resta), por lo que no se utiliza el campo funct
        .Control_Signal(CU_ALUOp),
        .aluOP(ALU_CTRL_OUT)
    );

    SIGN_EXTEND sign_extend(
        .in(inm),
        .out(SIGN_EXTEND_OUT)
    );

    MUX_BIN_32B mux_aluSrc(
        .Control_Signal(CU_ALUSrc),
        .data0(DR2_W),
        .data1(SIGN_EXTEND_OUT),
        .dataOut(MUX_ALUSRC_OUT)
    );

    MIPSALU alu(
        .ALUctl(ALU_CTRL_OUT),
        .A(DR1_W),
        .B(MUX_ALUSRC_OUT),
        .ALUOut(ALU_OUT),
        .Zero(Zero)
    );

    MUX_BIN_32B mux_MemToReg(
        .Control_Signal(CU_MemToReg),
        .data0(ALU_OUT),
        .data1(MEM_OUT),
        .dataOut(MUX_MEMTOREG_OUT)
    );

    Memory_Data memory(
        .clk(clk),
        .Address(ALU_OUT),
        .DataIN(DR2_W),
        .WtoM_enable(CU_MemWrite),
        .LfromM_enable(CU_MemRead),
        .DataOut(MEM_OUT)
    );


endmodule