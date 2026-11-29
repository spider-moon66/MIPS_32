
`timescale 1ns/1ps

/*Para realizar pruebas en este datapath, vamos a utilizar un agente de IA con el fin de evitar sesgos y probarlo en toda su
extensión y profundidad*/

module DTPI_TB;

    reg clk;
    reg [31:0] instruction;

    integer i;
    integer passed;
    integer failed;

    DTPI dut(
        .clk(clk),
        .instruction(instruction)
    );

    // Generador de reloj: periodo de 10 ns
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Ejecuta una instruccion durante un ciclo
    task execute_instruction;
        input [31:0] instr;
        begin
            @(negedge clk);
            instruction = instr;

            @(posedge clk);
            #1;
        end
    endtask

    // Verificacion automatica
    task check;
        input [31:0] actual;
        input [31:0] expected;

        begin
            if (actual === expected) begin
                passed = passed + 1;
                $display("[PASS] Esperado: %h | Obtenido: %h",
                          expected, actual);
            end
            else begin
                failed = failed + 1;
                $display("[FAIL] Esperado: %h | Obtenido: %h",
                          expected, actual);
            end
        end
    endtask

    initial begin

        instruction = 32'd0;
        passed = 0;
        failed = 0;

        // Inicializar registros
        // $t0 = 8, $t1 = 9, $t2 = 10, $t3 = 11

        #1;

        for(i = 0; i < 32; i = i + 1)
            dut.GP_Registers.mem[i] = 32'd0;

        dut.GP_Registers.mem[0] = 32'd0;
        dut.GP_Registers.mem[8] = 32'h12345678;
        dut.GP_Registers.mem[9] = 32'hFEDCBA98;

        // Inicializar memoria de datos

        for(i = 0; i < 4096; i = i + 1)
            dut.memory.mem[i] = 8'd0;

        $display("--------------------------------");
        $display(" INICIANDO PRUEBAS DEL DATAPATH ");
        $display("--------------------------------");

        // =================================
        // PRUEBA 1: SW $t0, 0($zero)
        // =================================

        $display("\nPRUEBA 1: SW en direccion 0");

        execute_instruction(
            {6'd43, 5'd0, 5'd8, 16'd0}
        );

        check(
            {dut.memory.mem[0],
             dut.memory.mem[1],
             dut.memory.mem[2],
             dut.memory.mem[3]},
            32'h12345678
        );

        // =================================
        // PRUEBA 2: SW $t1, 4($zero)
        // =================================

        $display("\nPRUEBA 2: SW en direccion 4");

        execute_instruction(
            {6'd43, 5'd0, 5'd9, 16'd4}
        );

        check(
            {dut.memory.mem[4],
             dut.memory.mem[5],
             dut.memory.mem[6],
             dut.memory.mem[7]},
            32'hFEDCBA98
        );

        // =================================
        // PRUEBA 3: LW $t2, 0($zero)
        // =================================

        $display("\nPRUEBA 3: LW desde direccion 0");

        execute_instruction(
            {6'd35, 5'd0, 5'd10, 16'd0}
        );

        check(
            dut.GP_Registers.mem[10],
            32'h12345678
        );

        // =================================
        // PRUEBA 4: LW $t3, 4($zero)
        // =================================

        $display("\nPRUEBA 4: LW desde direccion 4");

        execute_instruction(
            {6'd35, 5'd0, 5'd11, 16'd4}
        );

        check(
            dut.GP_Registers.mem[11],
            32'hFEDCBA98
        );

        // =================================
        // PRUEBA 5: REGISTRO ZERO
        // =================================

        $display("\nPRUEBA 5: Verificar registro ZERO");

        check(
            dut.GP_Registers.mem[0],
            32'd0
        );

        // =================================
        // RESULTADOS
        // =================================

        $display("\n--------------------------------");
        $display(" RESULTADOS FINALES");
        $display("--------------------------------");

        $display("Pruebas aprobadas: %0d", passed);
        $display("Pruebas fallidas:  %0d", failed);

        if(failed == 0)
            $display("RESULTADO: TODAS LAS PRUEBAS EXITOSAS");
        else
            $display("RESULTADO: SE DETECTARON ERRORES");

        $display("--------------------------------");

        $finish;
    end

endmodule
