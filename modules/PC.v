module PROGRAM_COUNTER(
    input clk,
    input [31:0] PC_dir,
    output reg [31:0] PC_read
);
    always @(posedge clk) begin

        PC_read <= PC_dir;

    end

endmodule