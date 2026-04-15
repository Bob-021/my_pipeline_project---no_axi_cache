module pc_plus_4_unit(
    input clk,
    input rst,
    input [31:0] pc_i,
    input pc_scr,
    input [31:0] pc_target,
    output reg  [31:0] pc_plus_4_o
);

    // always @(posedge clk) begin
    //     if (rst==1'b0  ) begin
    //         pc_plus_4_o = 32'b0;
    //         end
    //     else if (pc_scr == 1'b1)begin
    //         pc_plus_4_o = pc_target;
    //     end
            
    //     else begin
    //         pc_plus_4_o = pc_i + 4;
    //         end
    //     
    always @(*) begin
        if (rst==1'b0  ) begin
    pc_plus_4_o = 32'b0;
    end
        else if (pc_scr == 1'b1)begin
            pc_plus_4_o = pc_target;
        end
        
        else begin
            pc_plus_4_o = pc_i + 4;
    end
    end
    //     
endmodule