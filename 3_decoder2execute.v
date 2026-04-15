`include "defines.v"

module decoder2execute(
    input         clk,
    input         rst,
    input  [31:0] pc_plus_4_i,
    input  [31:0] pc_addr_i,
    input  [31:0] pc_inst_i,
    input  [31:0] R_data1_i,
    input  [31:0] R_data2_i,
    input  [31:0] imm_i,
    
    output [31:0] pc_addr_o,
    output [31:0] pc_plus_4_o,
    output [31:0] R_data1_o,
    output [31:0] R_data2_o,
    output [31:0] imm_o,
    output [31:0] pc_inst_o,
    
    //rs1 ,  rs2 , rd

    output [4:0]  rd_o ,
    output [4:0]  rs1_o,
    output [4:0]  rs2_o,

    //control signals
    input regwrite_i,
    input memwrite_i,
    input [1:0] result_src_i,
    input jump_i,
    input branch_i,
    input [3:0] alu_ctrl_i,
    input [2:0] imm_src_i,
    input alu_src_i,
    input [1:0] add_i,
    input       d2e_flush_i,

    output [1:0] add_o,
    output regwrite_o,
    output memwrite_o,
    output [1:0] result_src_o,
    output jump_o,
    output branch_o,
    output [3:0] alu_ctrl_o,
    output [2:0] imm_src_o,
    output alu_src_o

);
    wire  [4:0] rd_i;
    wire [4:0]  rs1_i;
    wire  [4:0] rs2_i;
    assign rd_i = pc_inst_i[`rd];
    assign rs1_i = pc_inst_i[`rs1];
    assign rs2_i = pc_inst_i[`rs2];


    dff_set #(.DW(2)) add_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(2'b00),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .data_i(add_i),
        .data_o(add_o)
    );
    
    dff_set #(.DW(32)) pc_inst_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(32'b0),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .data_i(pc_inst_i),
        .data_o(pc_inst_o)
    );
    
    dff_set #(.DW(5)) pc_rs1_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(5'b0),
        .data_i(rs1_i),
        .data_o(rs1_o)
    );

    dff_set #(.DW(5)) pc_rs2_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(5'b0),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .data_i(rs2_i),
        .data_o(rs2_o)
    );
    dff_set #(.DW(5)) pc_rd_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(5'b0),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .data_i(rd_i),
        .data_o(rd_o)
    );
    dff_set #(.DW(32)) pc_plus_4_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(32'b0),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .data_i(pc_plus_4_i),
        .data_o(pc_plus_4_o)
    );
    dff_set #(.DW(32)) pc_addr_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(32'b0),
        .data_i(pc_addr_i),
        .data_o(pc_addr_o)
    );
    dff_set #(.DW(32)) R_data1_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(32'b0),
        .data_i(R_data1_i),
        .data_o(R_data1_o)
    );
    dff_set #(.DW(32)) R_data2_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(32'b0),
        .data_i(R_data2_i),
        .data_o(R_data2_o)
    );
    dff_set #(.DW(32)) imm_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(32'b0),
        .data_i(imm_i),
        .data_o(imm_o)
    );


    //control signal 
    dff_set #(.DW(1)) regwrite_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(1'b0),
        .data_i(regwrite_i),
        .data_o(regwrite_o)
    );

    dff_set #(.DW(1)) memwrite_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(1'b0),
        .data_i(memwrite_i),
        .data_o(memwrite_o)
    );

    dff_set #(.DW(2)) result_src_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(2'b00),
        .data_i(result_src_i),
        .data_o(result_src_o)
    );

    dff_set #(.DW(1)) jump_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(1'b0),
        .data_i(jump_i),
        .data_o(jump_o)
    );

    dff_set #(.DW(1)) branch_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(1'b0),
        .data_i(branch_i),
        .data_o(branch_o)
    );

    dff_set #(.DW(4)) alu_ctrl_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(4'b0000),
        .data_i(alu_ctrl_i),
        .data_o(alu_ctrl_o)
    );

    dff_set #(.DW(3)) imm_src_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(3'b000),
        .data_i(imm_src_i),
        .data_o(imm_src_o)
    );

    dff_set #(.DW(1)) alu_src_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(d2e_flush_i),
        .stall(1'b1),
        .set_data(1'b0),
        .data_i(alu_src_i),
        .data_o(alu_src_o)
    );



    
endmodule