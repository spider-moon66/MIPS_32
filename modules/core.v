//Full datapath, equivalente a monociclo, aqui aun no se implementan los registros de pipelines
module MIPS_DPT(
    input clk,
    input reset
);

    wire [31:0] instruction;

    //Instruction memory instruction wires

    wire [5:0] opcode  = instruction[31:26];
    wire [4:0] rs      = instruction[25:21];
    wire [4:0] rt      = instruction[20:16];
    wire [4:0] rd      = instruction[15:11];
    wire [4:0] shamt   = instruction[10:6];
    wire [5:0] funct   = instruction[5:0];
    //Constant or address
    wire [15:0] inm    = instruction[15:0];

    //Control wires
    wire CU_RegWrite;
	wire CU_RegDst;
	wire CU_Branch;
	wire CU_MemWrite;
	wire CU_MemRead; 
	wire CU_MemToReg;
	wire [1:0] CU_ALUOp; 
	wire CU_ALUSrc;
    wire CU_Jump;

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

    wire [31:0] DR2_W;

    //Alu wires
    wire [31:0] ALU_OUT;

    //Memory data wires
    wire [31:0] MEM_OUT;

    //Zero wire
    wire Zero;

    //PC wires
    wire [31:0] PC_OUT;

    //Adder wires
    wire [31:0] INS_PLUS4;

    //SL2 wires
    wire [27:0] EXT_ZERO;

    //SL2 32 Bits
    wire [31:0] INM_ZERO;

    //MUX32B Jump
    wire [31:0] JUMP_ADDRESS;

    //ADDER BRANCH wires
    wire [31:0] BRANCH_ADDRESS;

    //MUX32 BRANCH wires
    wire [31:0] BRANCH_DIR;

    wire [31:0] ZERO_EXTEND_OUT;
    wire [31:0] IMM_OUT;

    assign IMM_OUT = (opcode == 6'd13)
               ? ZERO_EXTEND_OUT
               : SIGN_EXTEND_OUT;

    assign ZERO_EXTEND_OUT = {16'b0, inm};

    //Compuerta AND
    wire branch_signal = CU_Branch & Zero;

    Instruction_Memory IM(
        .AR(PC_OUT),
        .DR(instruction)
    );

    PROGRAM_COUNTER PC(
        .clk(clk),
        .reset(reset),
        .PC_dir(JUMP_ADDRESS),
        .PC_read(PC_OUT)
    );

    ADDER adderJ(
        .A(PC_OUT),
        .B(INS_PLUS4)
    );

    SL2 shiftAdder(
        .A(instruction[25:0]),
        .B(EXT_ZERO)
    );

    MUX_BIN_32B JumpMUX(
        .Control_Signal(CU_Jump),
        .data1({INS_PLUS4[31:28], EXT_ZERO}),
        .data0(BRANCH_DIR),
        .dataOut(JUMP_ADDRESS)
    );

    SL2_32B shiftBranch(
        .A(SIGN_EXTEND_OUT),
        .B(INM_ZERO)
    );

    ADDER_BRANCH adderB(
        .A(INS_PLUS4),
        .B(INM_ZERO),
        .C(BRANCH_ADDRESS)
    );

    MUX_BIN_32B branchMux(
        .Control_Signal(branch_signal),
        .data0(INS_PLUS4),
        .data1(BRANCH_ADDRESS),
        .dataOut(BRANCH_DIR)
    );


    Control_Unit control(
        .op(opcode),
        .MemWrite(CU_MemWrite),
        .RegWrite(CU_RegWrite),
        .MemRead(CU_MemRead),
        .MemToReg(CU_MemToReg),
        .ALUSrc(CU_ALUSrc),
        .ALUOp(CU_ALUOp),
        .RegDst(CU_RegDst),
        .Branch(CU_Branch),
        .Jump(CU_Jump)
    );

    MUX_BIN_5B mux_regDst(
        .Control_Signal(CU_RegDst),
        .data0(rt),
        .data1(rd),
        .dataOut(MUX_REGDST_OUT)
    );

    Registers GP_Registers(
        .clk(clk),
        .AR1(rs),
        .AR2(rt),
        .AW(MUX_REGDST_OUT),
        .DW(MUX_MEMTOREG_OUT),
        .DR1(DR1_W),
        .DR2(DR2_W),
        .WE(CU_RegWrite)
    );

    ALU_CTRL alu_control(
        .funct(funct),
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
        .data1(IMM_OUT),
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