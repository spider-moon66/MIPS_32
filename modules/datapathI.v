module DTPI(
    input clk,
    input [31:0] instruction
);

    wire [5:0] opcode = instruction[31:26];
    wire [5:0] rs = instruction[25:21];
    wire [5:0] rt = instruction[20:16];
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

    //Las salidas necesarias para el datapath I (inmediate) que incluye las instrucciones: lw, sw, beq, aritmeticas con inmediato
    Control_Unit control(
        .op(opcode),
        .MemWrite(CU_MemWrite),
        .RegWrite(CU_RegWrite),
        .MemRead(CU_MemRead),
        .MemToReg(CU_MemToReg),
        .ALUSrc(CU_ALUSrc),
        .branch(CU_Branch),
        .ALUOp(CU_ALUOp)
    );

    MUX_BIN_5B mux_regDst(
        .Control_Signal(CU_RegDst),
        .data0(rt),
        //En este datapath se podria dejar en 0, ya que no se utiliza el campo rd, pero se deja para futuras implementaciones
        .data1(Instruction[15:11]),
        .dataOut(MUX_REGDST_OUT)
    );

    

    Registers GP_Registers(
        .clk(clk),
        .AR1(rs),
        //En este datapath se podria dejar en 0, pero se deja para futuras implementaciones
        .AR2(Instruction[20:16]),
        .AW(MUX_REGDST_OUT),
        .DW()
    );


    ALU_CTRL alu_control(
        //Se conecta el campo funct de la instrucción pero en este datapath no se utiliza, ya que no se implementan instrucciones tipo R
        .funct(Instruction[5:0]),
        //Para todas las instrucciones de tipo I, el ALUOp es 00 (suma) o 01 (resta), por lo que no se utiliza el campo funct
        .Control_Signal(CU_ALUOp),
        .aluOP(ALU_CTRL_OUT)
    );

    MIPSALU alu(
        .ALUctl(ALU_CTRL_OUT),
        .A(),
        .B(),
        .ALUOut(),
        .Zero()
    );


endmodule