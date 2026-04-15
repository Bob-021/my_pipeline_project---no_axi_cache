`include "defines.v"
module regs(
    input              clk,
    input              rst,
    input       [31:0] inst_i,
    input       [31:0] W_data,
    input       [4:0] W_addr,
    output reg  [31:0] R_data1,
    output reg  [31:0] R_data2,
    input              W_en
);
    reg  [31:0] regs[0:31];
    wire [4:0] addr_1 = inst_i [`rs1]; 
    wire [4:0] addr_2 = inst_i [`rs2];
    always @(*) begin
        if (rst==1'b0) begin
            R_data1 = 32'h0;
        end 
        else if (addr_1 == 5'b00000) begin
            R_data1 = 32'h0;
        end
        else begin
            R_data1 = regs[addr_1];
        end
    end
    always @(*) begin
        if (rst==1'b0) begin
            R_data2 = 32'h0;
        end 
        else if (addr_2 == 5'b00000) begin
            R_data2 = 32'h0;
        end
        else begin
            R_data2 = regs[addr_2];
        end
    end
    
    integer i;
    always @(negedge clk)begin
		if(rst==1'b0)begin
			for(i=0;i<32;i=i+1)begin
				regs[i] <= 32'b0;
			end
		end
			
		else if (W_en&&W_addr!=5'b0) begin //写寄存器不能�??5'b0
			regs[W_addr]<= W_data;
			end
		
		end
    // integer i;
    // always @(*)begin
	// if(rst==1'b0)begin
	// 	for(i=0;i<32;i=i+1)begin
	// 		regs[i] = 32'b0;
	// 	end
	// end
	
	// else if (W_en&&W_addr!=5'b0) begin
	// 	regs[W_addr]= W_data;
	// 	end
		
	// end
endmodule 