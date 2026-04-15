`include "defines.v"
module ex(
    input  [31:0]  R_data1,
    input  [31:0]  R_data2,
    input  [31:0]  imm,
    input  [31:0]  pc_addr,
    input         alu_src,
    input  [3:0]  alu_ctrl,
    input         branch,
    input         jump,
    input  [1:0]  add,
    input  [31:0] inst_i,
    // input clk,




    input  [31:0]  forwarded_data_mem1,
    input  [31:0]  forwarded_data_mem2,
    input  [31:0]  regs_write_data,
    input  [1:0]   forward_A,
    input  [1:0]   forward_B,

    
    output        pc_scr,
    output [31:0] pc_target,
    output [31:0] write_data,
    output reg [31:0] alu_result,
    output [31:0] inst_o

);
    
    assign inst_o = inst_i;
    wire [31:0] scr_A;
    wire [31:0] scr_B;  
    wire [31:0] R_data2_FORWARDED;


    
    mux_4to1 inst_forward_B_mux_4to1 (
        .a        (R_data2),
        .b        (regs_write_data),
        .c        (forwarded_data_mem2),
        .d        (32'h0),
        .sel      (forward_B),
        .y        (R_data2_FORWARDED)
    );
    mux_4to1 inst_forward_A_mux_4to1 (
        .a        (R_data1),
        .b        (regs_write_data),
        .c        (forwarded_data_mem1),
        .d        (32'h0),
        .sel      (forward_A),
        .y        (scr_A)
    );
    assign write_data = R_data2_FORWARDED;
    wire zero_flag;
    reg inst_branch;
    wire set_less_than;
    wire set_less_than_unsigned;
    wire [2:0] funct3 = inst_i[14:12];
    wire [31:0] add_src;

   
    
    mux_2to1  inst_scr_B_mux_2to1 (
        .a        (R_data2_FORWARDED),
        .b        (imm    ),    
        .sel      (alu_src),
        .y        (scr_B)  
    );
    

    
    mux_4to1 inst_add_source_mux_4to1 (
        .a        (pc_addr),
        .b        (32'b0),
        .c        (scr_A),
        .d        (32'h0),
        .sel      (add),
        .y        (add_src)
    );
    
    assign pc_target = add_src + imm;
    
    

    
   
    //ALU
    always @(*) begin
        case(alu_ctrl)
            `ALU_add:begin
                alu_result = scr_A + scr_B;
            end
            `ALU_sub:begin
                alu_result = scr_A - scr_B;
            end
            `ALU_and:begin
                alu_result = scr_A & scr_B;
            end
            `ALU_or:begin
                alu_result = scr_A | scr_B;
            end
            `ALU_xor:begin
                alu_result = scr_A ^ scr_B;
            end
            `ALU_set_less_than:begin
                alu_result = $signed(scr_A) < $signed(scr_B) ? 32'b1 : 32'b0;
            end
            `ALU_set_less_than_unsigned:begin
                alu_result = (scr_A < scr_B) ? 32'b1 : 32'b0;
            end
            `ALU_shift_left:begin
                alu_result = scr_A << scr_B[4:0];
            end
            `ALU_shift_right:begin
                alu_result = scr_A >> scr_B[4:0];
            end
            `ALU_shift_right_arithmetic:begin
                alu_result = $signed(scr_A) >>> scr_B[4:0];
            end
            default:begin
                alu_result = 32'h0;
            end
        endcase
    end


        always @(*) begin
        inst_branch = 1'b0;
        if (branch) begin
            case(funct3)
                `INST_BEQ: begin
                    inst_branch = branch && (alu_result == 32'h0);
                end
                `INST_BNE: begin
                    inst_branch = branch && (alu_result != 32'h0);
                end
                // 对于其他分支指令，也应该使用直接比较或独立的比较信号
                // 例如，可以使用 ($signed(scr_A) < $signed(scr_B)) 等
                `INST_BLT: begin
                    inst_branch = branch && ($signed(scr_A) < $signed(scr_B));
                end
                `INST_BGE: begin
                    inst_branch = branch && ($signed(scr_A) >= $signed(scr_B));
                end
                `INST_BLTU: begin
                    inst_branch = branch && (scr_A < scr_B);
                end
                `INST_BGEU: begin
                    inst_branch = branch && (scr_A >= scr_B);
                end
                default: begin
                    inst_branch = 1'b0;
                end
            endcase
        end
    end

    // always @(posedge clk) begin
    //     pc_scr = jump || inst_branch;

    // end
    assign pc_scr = jump || inst_branch;
endmodule