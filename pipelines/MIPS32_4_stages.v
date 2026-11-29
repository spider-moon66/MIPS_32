module MIPS_DPT(
    input clk,
    input reset
);

    //==================================================
    // IF - Instruction Fetch
    //==================================================

    wire [31:0] instruction;
    wire [31:0] PC_OUT;
    wire [31:0] INS_PLUS4;

    wire [31:0] IFID_PC;
    wire [31:0] IFID_INSTRUCTION;

    Instruction_Memory IM(
        .AR(PC_OUT),
        .DR(instruction)
    );

    PROGRAM_COUNTER PC(
        .clk(clk),
        .reset(reset),
        .PC_dir(INS_PLUS4),
        .PC_read(PC_OUT)
    );

    ADDER adderJ(
        .A(PC_OUT),
        .B(INS_PLUS4)
    );

    IFID_STAGE IF_ID(
        .clk(clk),
        .reset(reset),
        .pc_plus4(INS_PLUS4),
        .instruction(instruction),
        .IFID_PC(IFID_PC),
        .IFID_INSTRUCTION(IFID_INSTRUCTION)
    );


    //==================================================
    // ID - Instruction Decode
    //==================================================

    // Instruction fields from IF/ID
    wire [5:0] opcode = IFID_INSTRUCTION[31:26];
    wire [4:0] rs     = IFID_INSTRUCTION[25:21];
    wire [4:0] rt     = IFID_INSTRUCTION[20:16];
    wire [4:0] rd     = IFID_INSTRUCTION[15:11];
    wire [5:0] funct  = IFID_INSTRUCTION[5:0];
    wire [15:0] inm   = IFID_INSTRUCTION[15:0];

    // Control Unit outputs
    wire CU_RegWrite;
    wire CU_RegDst;
    wire CU_Branch;
    wire CU_MemWrite;
    wire CU_MemRead;
    wire CU_MemToReg;
    wire [1:0] CU_ALUOp;
    wire CU_ALUSrc;
    wire CU_Jump;

    // Register file outputs
    wire [31:0] DR1_W;
    wire [31:0] DR2_W;

    // Immediate extension
    wire [31:0] SIGN_EXTEND_OUT;
    wire [31:0] ZERO_EXTEND_OUT;
    wire [31:0] IMM_ID;

    assign ZERO_EXTEND_OUT = {16'b0, inm};

    assign IMM_ID = (opcode == 6'd13)
                  ? ZERO_EXTEND_OUT
                  : SIGN_EXTEND_OUT;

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

    SIGN_EXTEND sign_extend(
        .in(inm),
        .out(SIGN_EXTEND_OUT)
    );

    // Register file is read in ID and written in WB
    wire [31:0] MUX_MEMTOREG_OUT;

    Registers GP_Registers(
        .clk(clk),
        .AR1(rs),
        .AR2(rt),
        .AW(MEMWB_DestReg),
        .DW(MUX_MEMTOREG_OUT),
        .DR1(DR1_W),
        .DR2(DR2_W),
        .WE(MEMWB_RegWrite)
    );

    // ID/EX outputs
    wire [31:0] IDEX_PC;
    wire [31:0] IDEX_RD1;
    wire [31:0] IDEX_RD2;
    wire [31:0] IDEX_IMM;

    wire [4:0] IDEX_RS;
    wire [4:0] IDEX_RT;
    wire [4:0] IDEX_RD;
    wire [5:0] IDEX_FUNCT;

    wire IDEX_RegDst;
    wire IDEX_ALUSrc;
    wire [1:0] IDEX_ALUOp;

    wire IDEX_Branch;
    wire IDEX_MemRead;
    wire IDEX_MemWrite;

    wire IDEX_RegWrite;
    wire IDEX_MemToReg;

    IDEX_STAGE ID_EX(
        .clk(clk),
        .reset(reset),

        .pc_plus4(IFID_PC),
        .read_data1(DR1_W),
        .read_data2(DR2_W),
        .immediate(IMM_ID),

        .rs(rs),
        .rt(rt),
        .rd(rd),
        .funct(funct),

        .RegDst(CU_RegDst),
        .ALUSrc(CU_ALUSrc),
        .ALUOp(CU_ALUOp),

        .Branch(CU_Branch),
        .MemRead(CU_MemRead),
        .MemWrite(CU_MemWrite),

        .RegWrite(CU_RegWrite),
        .MemToReg(CU_MemToReg),

        .IDEX_PC(IDEX_PC),
        .IDEX_RD1(IDEX_RD1),
        .IDEX_RD2(IDEX_RD2),
        .IDEX_IMM(IDEX_IMM),

        .IDEX_RS(IDEX_RS),
        .IDEX_RT(IDEX_RT),
        .IDEX_RD(IDEX_RD),
        .IDEX_FUNCT(IDEX_FUNCT),

        .IDEX_RegDst(IDEX_RegDst),
        .IDEX_ALUSrc(IDEX_ALUSrc),
        .IDEX_ALUOp(IDEX_ALUOp),

        .IDEX_Branch(IDEX_Branch),
        .IDEX_MemRead(IDEX_MemRead),
        .IDEX_MemWrite(IDEX_MemWrite),

        .IDEX_RegWrite(IDEX_RegWrite),
        .IDEX_MemToReg(IDEX_MemToReg)
    );


    //==================================================
    // EX - Execute
    //==================================================

    wire [3:0] ALU_CTRL_OUT;
    wire [31:0] MUX_ALUSRC_OUT;
    wire [31:0] ALU_OUT;
    wire Zero;

    wire [4:0] MUX_REGDST_OUT;

    // Destination register selection
    MUX_BIN_5B mux_regDst(
        .Control_Signal(IDEX_RegDst),
        .data0(IDEX_RT),
        .data1(IDEX_RD),
        .dataOut(MUX_REGDST_OUT)
    );

    // ALU control
    ALU_CTRL alu_control(
        .funct(IDEX_FUNCT),
        .Control_Signal(IDEX_ALUOp),
        .aluOP(ALU_CTRL_OUT)
    );

    // ALU input selection
    MUX_BIN_32B mux_aluSrc(
        .Control_Signal(IDEX_ALUSrc),
        .data0(IDEX_RD2),
        .data1(IDEX_IMM),
        .dataOut(MUX_ALUSRC_OUT)
    );

    // Main ALU
    MIPSALU alu(
        .ALUctl(ALU_CTRL_OUT),
        .A(IDEX_RD1),
        .B(MUX_ALUSRC_OUT),
        .ALUOut(ALU_OUT),
        .Zero(Zero)
    );

    // Branch target calculation
    wire [31:0] INM_ZERO;
    wire [31:0] BRANCH_ADDRESS;

    SL2_32B shiftBranch(
        .A(IDEX_IMM),
        .B(INM_ZERO)
    );

    ADDER_BRANCH adderB(
        .A(IDEX_PC),
        .B(INM_ZERO),
        .C(BRANCH_ADDRESS)
    );

    // EX/MEM outputs
    wire [31:0] EXMEM_ALU;
    wire EXMEM_Zero;
    wire [31:0] EXMEM_BRANCH;
    wire [31:0] EXMEM_WriteData;
    wire [4:0] EXMEM_DestReg;

    wire EXMEM_Branch;
    wire EXMEM_MemRead;
    wire EXMEM_MemWrite;
    wire EXMEM_RegWrite;
    wire EXMEM_MemToReg;

    EXMEM_STAGE EX_MEM(
        .clk(clk),
        .reset(reset),

        .alu_result(ALU_OUT),
        .zero(Zero),
        .branch_target(BRANCH_ADDRESS),
        .write_data(IDEX_RD2),
        .dest_reg(MUX_REGDST_OUT),

        .Branch(IDEX_Branch),
        .MemRead(IDEX_MemRead),
        .MemWrite(IDEX_MemWrite),

        .RegWrite(IDEX_RegWrite),
        .MemToReg(IDEX_MemToReg),

        .EXMEM_ALU(EXMEM_ALU),
        .EXMEM_Zero(EXMEM_Zero),
        .EXMEM_BRANCH(EXMEM_BRANCH),
        .EXMEM_WriteData(EXMEM_WriteData),
        .EXMEM_DestReg(EXMEM_DestReg),

        .EXMEM_Branch(EXMEM_Branch),
        .EXMEM_MemRead(EXMEM_MemRead),
        .EXMEM_MemWrite(EXMEM_MemWrite),

        .EXMEM_RegWrite(EXMEM_RegWrite),
        .EXMEM_MemToReg(EXMEM_MemToReg)
    );


    //==================================================
    // MEM - Memory Access
    //==================================================

    wire [31:0] MEM_OUT;

    Memory_Data memory(
        .clk(clk),
        .Address(EXMEM_ALU),
        .DataIN(EXMEM_WriteData),
        .WtoM_enable(EXMEM_MemWrite),
        .LfromM_enable(EXMEM_MemRead),
        .DataOut(MEM_OUT)
    );

    // MEM/WB outputs
    wire [31:0] MEMWB_MemData;
    wire [31:0] MEMWB_ALU;
    wire [4:0] MEMWB_DestReg;

    wire MEMWB_RegWrite;
    wire MEMWB_MemToReg;

    MEMWB_STAGE MEM_WB(
        .clk(clk),
        .reset(reset),

        .memory_data(MEM_OUT),
        .alu_result(EXMEM_ALU),
        .dest_reg(EXMEM_DestReg),

        .RegWrite(EXMEM_RegWrite),
        .MemToReg(EXMEM_MemToReg),

        .MEMWB_MemData(MEMWB_MemData),
        .MEMWB_ALU(MEMWB_ALU),
        .MEMWB_DestReg(MEMWB_DestReg),

        .MEMWB_RegWrite(MEMWB_RegWrite),
        .MEMWB_MemToReg(MEMWB_MemToReg)
    );


    //==================================================
    // WB - Write Back
    //==================================================

    MUX_BIN_32B mux_MemToReg(
        .Control_Signal(MEMWB_MemToReg),
        .data0(MEMWB_ALU),
        .data1(MEMWB_MemData),
        .dataOut(MUX_MEMTOREG_OUT)
    );

endmodule