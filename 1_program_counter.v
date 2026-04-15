module program_counter(
    input wire        clk,
    input wire        rst,
    input wire [31:0] pc_plus_4,
    input wire [31:0] pc_target,
    input wire        pc_scr,
    input wire        pc_stall,
    // input wire        pc_flush,  
    output reg [31:0] pc_out,
    output reg [31:0] pc_out_reg
);

//     wire [31:0] pc;
//     mux_2to1  inst_mux_2to1 (
//     .a                 (pc_plus_4),
//     .b                 (pc_target),
//     .sel               (pc_scr),
//     .y                 (pc)
// );
//     always @(posedge clk or posedge rst) begin
//         if (rst==1'b0) begin
//             pc_out <= 32'h0;
//         end else if  (pc_stall) begin
//             pc_out <= pc; 
//         end
//     end


    //pre_if
    always @(*) begin
        if (rst==1'b0 ) begin
            pc_out_reg = 32'h0;
        end else if (pc_stall == 1'b1)  begin
            case(pc_scr)
                1'b0:begin
                    pc_out_reg = pc_plus_4;
                end
                1'b1:begin
                    pc_out_reg = pc_target;
                end
                default:begin
                    pc_out_reg = 32'b0;
                end
            endcase
        end
    end
    
    always @(posedge clk) begin
    if (rst == 1'b0)
        pc_out <= 32'h0;
    else  
        pc_out <= pc_out_reg;
end
//    always @(posedge clk or negedge rst) begin
//        if (rst==1'b0 ) begin
//            pc_out <= 32'h0;
//        end else if  (pc_stall) begin
//            case(pc_scr)
//                1'b0:begin
//                    pc_out <= pc_plus_4;
//                end
//                1'b1:begin
//                    pc_out <= pc_target;
//                end
//                default:begin
//                    pc_out <= 32'b0;
//                end
//            endcase
//        end
//    end
    

endmodule