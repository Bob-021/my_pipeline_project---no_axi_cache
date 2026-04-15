`include "defines.v"
module fetch(
    input         clk,
    input         rst,
    input  [31:0] inst_i,//pc_inst_i
    input  [31:0] inst_addr_i,//pc_inst_addr_i
    input  [31:0] pc_plus_4_i,
    input         fetch_stall_i,
    input         fetch_flush_i,
    output [31:0] inst_o,
    output [31:0] inst_addr_o,
    output [31:0] pc_plus_4_o,


    output [4:0] fetch_rs1,
    output [4:0] fetch_rs2
);

    dff_set #(.DW(32)) inst_dff_set1 (
        .clk(clk),
        .rst(rst),
        .set_data(`INST_NOP),
        .flush(fetch_flush_i),
        .stall(fetch_stall_i),
        .data_i(inst_i),
        .data_o(inst_o)
    );
    dff_set #(.DW(32)) inst_dff_set2 (
        .clk(clk),
        .rst(rst),
        .set_data(32'b0),
        .flush(fetch_flush_i),
        .stall(fetch_stall_i),
        .data_i(inst_addr_i),
        .data_o(inst_addr_o)
    );
    dff_set #(.DW(32)) inst_dff_set3 (
        .clk(clk),
        .rst(rst),
        .set_data(32'b0),
        .data_i(pc_plus_4_i),
        .flush(fetch_flush_i),
        .stall(fetch_stall_i),
        .data_o(pc_plus_4_o)
    );
    assign fetch_rs1 = inst_o[19:15];
    assign fetch_rs2 = inst_o[24:20];
endmodule