module Memory_Data( //memoria génerica de 32 bits
    input clk,
    input reset,
    input [31:0] Address,
    input [31:0] DataIN,
    input WtoM_enable, //escribir a memoria
    input LfromM_enable, //leer y cargar desde memoria
    output reg [31:0] DataOut
);
    //La memoria asociada con mips 32 es de 4gb pero por fines practicos esta es de 4 kiB
    reg [7:0]mem[0:4095];

    always @(*) begin
        //Big endian
        /*Las palabras de 32 bits se tienen que guardar y cargar en un orden, 
        en este caso, los dos bits menos significativos de los multiplos de 
        4 en binario son 00, asi se impide acceder a mitad de una palabra*/
        DataOut = 32'b0;

        if((LfromM_enable == 1) 
            && (Address[1:0] == 2'b00) 
            && (Address <= 4092))begin
                
            DataOut[31:24] <= mem[Address];
            DataOut[23:16] <= mem[Address + 1];
            DataOut[15:8] <= mem[Address + 2];
            DataOut[7:0] <= mem[Address + 3];
        end
    end

    always @(posedge clk) begin
        if((WtoM_enable == 1) && 
            (Address[1:0] == 2'b00) && 
            (Address <= 4092))begin

            mem[Address] <= DataIN[31:24];
            mem[Address + 1] <= DataIN[23:16];
            mem[Address + 2] <= DataIN[15:8];
            mem[Address + 3] <= DataIN[7:0];

        end
    end

    initial begin
        $readmemb("gen_mem.txt", mem);
    end

endmodule