`timescale 1ns/1ps
 
// Testbench de shell_sort.asm sobre el monociclo MIPS_DPT.
// Requiere en la carpeta de simulacion: instruction_memory.txt (programa)
// y gen_mem.txt (word 0 = n, desde el word 1 el arreglo). data.txt es opcional.
// Requiere Instruction_Memory.v con el limite ampliado (AR < 4096).
module SHELL_SORT_TB;
 
    localparam END_PC     = 32'h0000007C; // bucle final del programa
    localparam MAX_N      = 1023;
    localparam MAX_CYCLES = 2000000;
 
    reg clk;
    reg reset;
 
    integer i, j, n, cycles, errors;
 
    reg signed [31:0] expected [0:MAX_N-1]; // copia de referencia ordenada
    reg signed [31:0] tmp;
    reg signed [31:0] got;
    reg [31:0] w;
 
    MIPS_DPT dut(
        .clk(clk),
        .reset(reset)
    );
 
    // Reloj de 10 ns
    always #5 clk = ~clk;
 
    // Lee una palabra de 32 bits (big-endian) de la memoria de datos.
    function [31:0] mem_word;
        input integer addr;
        begin
            mem_word = {dut.memory.mem[addr],
                        dut.memory.mem[addr+1],
                        dut.memory.mem[addr+2],
                        dut.memory.mem[addr+3]};
        end
    endfunction
 
    initial begin
        clk    = 0;
        reset  = 1;
        errors = 0;
 
        // Esperar a que los bloques initial del DUT carguen las memorias.
        #1;
 
        // n y arreglo original, tal como los cargo gen_mem.txt.
        w = mem_word(0);
        if ((^w === 1'bx) || (w > MAX_N)) begin
            $display("ERROR: n invalido (%h). Revisa gen_mem.txt", w);
            $finish;
        end
        n = w;
 
        // Referencia: copia del arreglo ordenada con burbuja (con signo).
        for (i = 0; i < n; i = i + 1)
            expected[i] = mem_word(4 + 4*i);
 
        for (i = 0; i < n; i = i + 1)
            for (j = 0; j < n - 1 - i; j = j + 1)
                if (expected[j] > expected[j+1]) begin
                    tmp           = expected[j];
                    expected[j]   = expected[j+1];
                    expected[j+1] = tmp;
                end
 
        $display("Shell sort: n = %0d", n);
 
        // Reset de 2 ciclos y ejecutar hasta llegar al bucle final.
        repeat (2) @(posedge clk);
        #1 reset = 0;
 
        cycles = 0;
        while (dut.PC_OUT !== END_PC && cycles < MAX_CYCLES) begin
            @(posedge clk);
            #1;
            cycles = cycles + 1;
        end
 
        if (dut.PC_OUT !== END_PC) begin
            $display("ERROR: el programa no termino en %0d ciclos (PC = %h)", MAX_CYCLES, dut.PC_OUT);
            $finish;
        end
 
        $display("El programa termino en %0d ciclos", cycles);
 
        // Comparar el arreglo en memoria contra la referencia.
        for (i = 0; i < n; i = i + 1) begin
            got = mem_word(4 + 4*i);
            if (got !== expected[i]) begin
                $display("ERROR: a[%0d] esperado %0d | obtenido %0d", i, expected[i], got);
                errors = errors + 1;
            end
        end
 
        // n no debe haberse modificado.
        if (mem_word(0) !== n) begin
            $display("ERROR: se modifico n en memoria");
            errors = errors + 1;
        end
 
        if (errors == 0) begin
            $display("PASS: arreglo ordenado correctamente");
            $write("Resultado:");
            for (i = 0; i < n; i = i + 1)
                $write(" %0d", $signed(mem_word(4 + 4*i)));
            $write("\n");
        end
        else
            $display("FAIL: %0d errores", errors);
 
        $finish;
    end
 
endmodule