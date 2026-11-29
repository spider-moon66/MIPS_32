
`timescale 1ns/1ps

module MIPS_DPT_TB;

    reg clk;
    reg reset;

    integer i;

    MIPS_DPT dut(
        .clk(clk),
        .reset(reset)
    );

    // Reloj de 10 ns
    always #5 clk = ~clk;

    // Carga una instruccion de 32 bits en la memoria,
    // respetando el orden big-endian de Instruction_Memory.
    task load_instruction;
        input integer address;
        input [31:0] instruction;
        begin
            dut.IM.mem[address]   = instruction[31:24];
            dut.IM.mem[address+1] = instruction[23:16];
            dut.IM.mem[address+2] = instruction[15:8];
            dut.IM.mem[address+3] = instruction[7:0];
        end
    endtask

    // Comprueba el valor de un registro.
    task check_register;
        input integer reg_number;
        input [31:0] expected;
        begin
            if (dut.GP_Registers.mem[reg_number] !== expected) begin
                $display("ERROR: Registro $%0d", reg_number);
                $display("Esperado: %h | Obtenido: %h",
                    expected, dut.GP_Registers.mem[reg_number]);
                $finish;
            end
            else begin
                $display("PASS: Registro $%0d = %h",
                    reg_number, expected);
            end
        end
    endtask

    // Comprueba el PC.
    task check_pc;
        input [31:0] expected;
        begin
            if (dut.PC_OUT !== expected) begin
                $display("ERROR: PC");
                $display("Esperado: %h | Obtenido: %h",
                    expected, dut.PC_OUT);
                $finish;
            end
            else begin
                $display("PASS: PC = %h", expected);
            end
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;

        // Esperar a que terminen los bloques initial del DUT.
        #1;

        // Inicializar memorias.
        for (i = 0; i < 4096; i = i + 1) begin
            dut.IM.mem[i] = 8'h00;
            dut.memory.mem[i] = 8'h00;
        end

        // Inicializar banco de registros.
        for (i = 0; i < 32; i = i + 1) begin
            dut.GP_Registers.mem[i] = 32'h00000000;
        end

        // Valores iniciales.
        dut.GP_Registers.mem[1] = 32'hFFFFFFF6; // -10
        dut.GP_Registers.mem[2] = 32'h00000003; // 3
        dut.GP_Registers.mem[0] = 32'h00000000; // $zero

        // =========================================
        // PROGRAMA MIPS
        // =========================================

        // 0: add $3, $1, $2
        load_instruction(0, 32'h00221820);

        // 4: sub $4, $1, $2
        load_instruction(4, 32'h00222022);

        // 8: and $5, $1, $2
        load_instruction(8, 32'h00222824);

        // 12: or $6, $1, $2
        load_instruction(12, 32'h00223025);

        // 16: slt $7, $1, $2
        load_instruction(16, 32'h0022382A);

        // 20: addi $8, $1, -5
        load_instruction(20, 32'h2428FFFB);

        // 24: ori $9, $0, 0x1234
        load_instruction(24, 32'h34091234);

        // 28: sw $3, 0($0)
        load_instruction(28, 32'hAC030000);

        // 32: lw $10, 0($0)
        load_instruction(32, 32'h8C0A0000);

        // 36: beq $10, $1, 1
        load_instruction(36, 32'h11410001);

        // 40: beq $10, $3, 0
        load_instruction(40, 32'h11430000);

        // 44: j 0
        load_instruction(44, 32'h08000000);

        // =========================================
        // RESET
        // =========================================

        @(posedge clk);
        #1;

        check_pc(32'd0);

        reset = 0;

        // =========================================
        // INSTRUCCION 1: ADD
        // =========================================

        @(posedge clk);
        #1;

        check_register(3, 32'hFFFFFFF9);
        check_pc(32'd4);

        // =========================================
        // INSTRUCCION 2: SUB
        // =========================================

        @(posedge clk);
        #1;

        check_register(4, 32'hFFFFFFF3);
        check_pc(32'd8);

        // =========================================
        // INSTRUCCION 3: AND
        // =========================================

        @(posedge clk);
        #1;

        check_register(5, 32'h00000002);
        check_pc(32'd12);

        // =========================================
        // INSTRUCCION 4: OR
        // =========================================

        @(posedge clk);
        #1;

        check_register(6, 32'hFFFFFFF7);
        check_pc(32'd16);

        // =========================================
        // INSTRUCCION 5: SLT
        // =========================================

        @(posedge clk);
        #1;

        check_register(7, 32'h00000001);
        check_pc(32'd20);

        // =========================================
        // INSTRUCCION 6: ADDI
        // =========================================

        @(posedge clk);
        #1;

        check_register(8, 32'hFFFFFFF1);
        check_pc(32'd24);

        // =========================================
        // INSTRUCCION 7: ORI
        // =========================================

        @(posedge clk);
        #1;

        check_register(9, 32'h00001234);
        check_pc(32'd28);

        // =========================================
        // INSTRUCCION 8: SW
        // =========================================

        @(posedge clk);
        #1;

        if ({dut.memory.mem[0],
             dut.memory.mem[1],
             dut.memory.mem[2],
             dut.memory.mem[3]} !== 32'hFFFFFFF9) begin

            $display("ERROR: SW");
            $display("Esperado: FFFFFFF9 | Obtenido: %h",
                {dut.memory.mem[0],
                 dut.memory.mem[1],
                 dut.memory.mem[2],
                 dut.memory.mem[3]});
            $finish;
        end
        else begin
            $display("PASS: SW - Memoria[0] = FFFFFFF9");
        end

        check_pc(32'd32);

        // =========================================
        // INSTRUCCION 9: LW
        // =========================================

        @(posedge clk);
        #1;

        check_register(10, 32'hFFFFFFF9);
        check_pc(32'd36);

        // =========================================
        // INSTRUCCION 10: BEQ NO TOMADO
        // =========================================

        #1;

        if (dut.branch_signal !== 1'b0) begin
            $display("ERROR: BEQ debia ser NO TOMADO");
            $finish;
        end
        else begin
            $display("PASS: BEQ no tomado");
        end

        @(posedge clk);
        #1;

        check_pc(32'd40);

        // =========================================
        // INSTRUCCION 11: BEQ TOMADO
        // =========================================

        #1;

        if (dut.branch_signal !== 1'b1) begin
            $display("ERROR: BEQ debia ser TOMADO");
            $finish;
        end
        else begin
            $display("PASS: BEQ tomado");
        end

        @(posedge clk);
        #1;

        check_pc(32'd44);

        // =========================================
        // INSTRUCCION 12: JUMP
        // =========================================

        #1;

        if (dut.CU_Jump !== 1'b1) begin
            $display("ERROR: Control de JUMP");
            $finish;
        end

        if (dut.JUMP_ADDRESS !== 32'd0) begin
            $display("ERROR: Direccion de JUMP");
            $display("Esperado: 00000000 | Obtenido: %h",
                dut.JUMP_ADDRESS);
            $finish;
        end

        @(posedge clk);
        #1;

        check_pc(32'd0);

        // =========================================
        // FIN
        // =========================================

        $display("--------------------------------");
        $display("TODAS LAS PRUEBAS FUERON EXITOSAS");
        $display("--------------------------------");

        $finish;

    end

endmodule
