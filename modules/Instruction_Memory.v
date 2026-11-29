
module Instruction_Memory(
	input [31:0] AR,//read AR
	output reg [31:0] DR //Instruction
	);
	
	reg [7:0]mem[0:4095];
	
	always @(*) begin
		//solo vamos a implementar 12 instrucciones
		if((AR < 48) && (AR[1:0] == 2'b00)) begin
			DR[31:24] = mem[AR];
            DR[23:16] = mem[AR + 1];
            DR[15:8] = mem[AR + 2];
            DR[7:0] = mem[AR + 3];
		end
		else begin
			DR = 32'b0;
		end 
	end
	
	initial begin
		$readmemb("instruction_memory.txt", mem);
	end
	
endmodule
