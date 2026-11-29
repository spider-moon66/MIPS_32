module PROGRAM_COUNTER(
    input clk,
    input reset,
    input [31:0] PC_dir,
    output reg [31:0] PC_read
);

    always @(posedge clk) begin
        if(reset == 1) begin
            PC_read <= 32'd0;
        end
        else begin
            PC_read <= PC_dir;
        end
    end

endmodule