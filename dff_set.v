
module dff_set #(parameter DW = 32
)
(
	input wire clk ,
	input wire rst ,
	input wire [DW-1:0] set_data,
	input wire [DW-1:0] data_i,
	input wire stall,
	input wire flush,
	output reg [DW-1:0] data_o

);
	always @(posedge clk) begin
		if (rst==1'b0 || flush==1'b1)
			data_o<=set_data;
		else if (stall==1'b1)
			data_o<=data_i;
	end


endmodule