module hazard_unit(
    //input clk,
    input regs_write_writeback_stage,
    input regs_write_mem_stage,
    input [4:0] rs1_ex_stage,
    input [4:0] rs2_ex_stage,
    input [4:0] rs1_dec_stage,
    input [4:0] rs2_dec_stage,
    input [1:0] result_src_ex_stage,
    input [4:0] rd_ex_stage,
    input [4:0] rd_writeback_stage,
    input [4:0] rd_mem_stage,
    input       ex_pc_src,
    output reg stall_fetch_stage,
    output reg stall_dec_stage,
    output     flush_ex_stage,
    output     flush_dec_stage,
    output  reg [1:0] forward_A,
    output  reg [1:0] forward_B

);
    reg lw_stall_flag;
//     //数据冒险
//     reg [1:0] forward_A_inst;
//     reg [1:0] forward_B_inst;
//     always @(*) begin
//     forward_A_inst = 2'b00;  // default not forwarding
  

//     //mem first
//     if ((regs_write_mem_stage && (rs1_ex_stage == rd_mem_stage)) && (rs1_ex_stage != 5'b0)) begin
//         forward_A_inst = 2'b10;
//     end 
//     //writeback second
//     else if ((regs_write_writeback_stage && (rs1_ex_stage == rd_writeback_stage)) && (rs1_ex_stage != 5'b0)) begin
//         forward_A_inst = 2'b01;
//     end
// end
//     always @(*) begin
//     forward_B_inst = 2'b00;  // default not forwarding
//     if ((regs_write_mem_stage && (rs2_ex_stage == rd_mem_stage)) && (rs2_ex_stage != 5'b0)) begin
//         forward_B_inst = 2'b10;
//     end 
//     else if ((regs_write_writeback_stage && (rs2_ex_stage == rd_writeback_stage)) && (rs2_ex_stage != 5'b0)) begin
//         forward_B_inst = 2'b01;
//     end
// end
//     always @(posedge clk) begin
//         forward_A <= forward_A_inst;
//         forward_B <= forward_B_inst;
//     end
    //数据冒险
    always @(*) begin
    forward_A = 2'b00;  // default not forwarding
  

    //mem first
    if ((regs_write_mem_stage && (rs1_ex_stage == rd_mem_stage)) && (rs1_ex_stage != 5'b0)) begin
        forward_A = 2'b10;
    end 
    //writeback second
    else if ((regs_write_writeback_stage && (rs1_ex_stage == rd_writeback_stage)) && (rs1_ex_stage != 5'b0)) begin
        forward_A = 2'b01;
    end
end
    always @(*) begin
    forward_B = 2'b00;  // default not forwarding
    if ((regs_write_mem_stage && (rs2_ex_stage == rd_mem_stage)) && (rs2_ex_stage != 5'b0)) begin
        forward_B = 2'b10;
    end 
    else if ((regs_write_writeback_stage && (rs2_ex_stage == rd_writeback_stage)) && (rs2_ex_stage != 5'b0)) begin
        forward_B = 2'b01;
    end
end
//     always @(*) begin
//     forward_A = 2'b00;  

//     // 优先前递 WB 阶段的结果
//     if ((regs_write_writeback_stage && (rs1_ex_stage == rd_writeback_stage)) && (rs1_ex_stage != 5'b0)) begin
//         forward_A = 2'b01;
//     end
//     // 其次前递 MEM 阶段的结果
//     else if ((regs_write_mem_stage && (rs1_ex_stage == rd_mem_stage)) && (rs1_ex_stage != 5'b0)) begin
//         forward_A = 2'b10;
//     end 
// end
//    always @(*) begin
//     forward_B = 2'b00;  

//     // 优先前递 WB 阶段的结果
//     if ((regs_write_writeback_stage && (rs2_ex_stage == rd_writeback_stage)) && (rs2_ex_stage != 5'b0)) begin
//         forward_B = 2'b01;
//     end
//     // 其次前递 MEM 阶段的结果
//     else if ((regs_write_mem_stage && (rs2_ex_stage == rd_mem_stage)) && (rs2_ex_stage != 5'b0)) begin
//         forward_B = 2'b10;
//     end 
// end

    //load冒险
    always @(*) begin
        if (((rs1_dec_stage == rd_ex_stage) || (rs2_dec_stage == rd_ex_stage)) && (result_src_ex_stage == 2'b01)) begin
            stall_fetch_stage = 1'b0;
            stall_dec_stage = 1'b0;
            
            lw_stall_flag = 1'b1;
        end
        else begin
            stall_fetch_stage = 1'b1;
            stall_dec_stage = 1'b1;
            
            lw_stall_flag = 1'b0;
        end
     
    end

    //分支冒险
    assign  flush_dec_stage = ex_pc_src;
    assign  flush_ex_stage = ex_pc_src || lw_stall_flag;




endmodule 