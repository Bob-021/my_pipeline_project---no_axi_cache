`include "defines.v"
module ex2data_mem(
    input         clk,
    input         rst,
    input  [31:0] alu_result_i,
    input  [31:0] write_data_i,
    input  [31:0] pc_plus_4_i,
    input  [31:0] pc_target_i,
    output [31:0] pc_plus_another_o,
    input  [4:0]  rd_i,
    output [31:0] alu_result_o,
    output [31:0] write_data_o,
    output [31:0] pc_plus_4_o,
    output [4:0]  rd_o,
    output reg [31:0] forward_ex1,
    output reg [31:0] forward_ex2,
    output [2:0] funct3_o,
    input  [31:0]   pc_inst_i,

    //control signals
    input regwrite_i,
    input memwrite_i,
    input [1:0] result_src_i,

    output regwrite_o,
    output memwrite_o,
    output [1:0] result_src_o
);
    wire  [6:0] opcode;
    
    wire  [31:0] pc_inst_o;
    assign opcode = pc_inst_o[6:0];
    assign funct3_o = pc_inst_o[14:12];

    wire  [31:0] pc_target_o;
    wire  [31:0] inst_alu_result_o;
    wire  [31:0] inst_pc_plus_4_o;

    dff_set #(.DW(32)) pc_inst_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(32'b0),
        .flush(1'b0),
        .stall(1'b1),
        .data_i(pc_inst_i),
        .data_o(pc_inst_o)
    );

    dff_set #(.DW(32)) pc_target_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(1'b0),
        .stall(1'b1),
        .set_data(32'b0),
        .data_i(pc_target_i),
        .data_o(pc_target_o)
    );
    dff_set #(.DW(32)) alu_result_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(1'b0),
        .stall(1'b1),
        .set_data(32'b0),
        .data_i(alu_result_i),
        .data_o(inst_alu_result_o)
    );
    dff_set #(.DW(32)) write_data_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(1'b0),
        .stall(1'b1),
        .set_data(32'b0),
        .data_i(write_data_i),
        .data_o(write_data_o)
    );
    dff_set #(.DW(32)) pc_plus_4_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(1'b0),
        .stall(1'b1),
        .set_data(32'b0),
        .data_i(pc_plus_4_i),
        .data_o(inst_pc_plus_4_o)
    );
    dff_set #(.DW(5)) rd_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(1'b0),
        .stall(1'b1),
        .set_data(5'b0),
        .data_i(rd_i),
        .data_o(rd_o)
    );

    // always@(posedge clk) begin
    //     case(opcode)
    //         `INST_LUI,`INST_AUIPC:
    //             forward_ex1 <= pc_plus_another_o;
                
    //         `INST_JAL,`INST_JALR:
    //             forward_ex1 <= inst_pc_plus_4_o;
    //         default:
    //             forward_ex1 <= inst_alu_result_o;
    //     endcase
    // end
    // always @(posedge clk) begin
    //     case(opcode)
    //         `INST_LUI,`INST_AUIPC:
    //             forward_ex2 <= pc_plus_another_o;
                
    //         `INST_JAL,`INST_JALR:
    //             forward_ex2 <= inst_pc_plus_4_o;          
    //         default:
    //             forward_ex2 <= inst_alu_result_o;
    //     endcase
        
    // end
    always @(*) begin
        case(opcode)
            `INST_LUI,`INST_AUIPC:
                forward_ex1 = pc_plus_another_o;
            `INST_JAL,`INST_JALR:
                forward_ex1 = inst_pc_plus_4_o;
            default:
                forward_ex1 = inst_alu_result_o;
        endcase
    end
    always @(*) begin
        case(opcode)
            `INST_LUI,`INST_AUIPC:
                forward_ex2 = pc_plus_another_o;
            `INST_JAL,`INST_JALR:
                forward_ex2 = inst_pc_plus_4_o;
            default:
                forward_ex2 = inst_alu_result_o;
        endcase
    end
    


    assign pc_plus_another_o = pc_target_o;
    assign alu_result_o = inst_alu_result_o;
    assign pc_plus_4_o = inst_pc_plus_4_o;


    //control signals
    dff_set #(.DW(1)) regwrite_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(1'b0),
        .flush(1'b0),
        .stall(1'b1),
        .data_i(regwrite_i),
        .data_o(regwrite_o)
    );
    dff_set #(.DW(1)) memwrite_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(1'b0),
        .stall(1'b1),
        .set_data(1'b0),
        .data_i(memwrite_i),
        .data_o(memwrite_o)
    );
    dff_set #(.DW(2)) result_src_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(1'b0),
        .stall(1'b1),
        .set_data(2'b0),
        .data_i(result_src_i),
        .data_o(result_src_o)
    );
endmodule