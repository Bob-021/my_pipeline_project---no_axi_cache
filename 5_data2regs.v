module data2regs(
    input         clk,
    input         rst,
    input  [1:0]  result_src,
    input  [31:0] ALU_result_i,
    input  [31:0] R_data_i,
    input  [31:0] pc_plus_4_i,
    input  [31:0] pc_plus_another,
    input  [4:0]  rd_i,
    output [4:0]  rd_o,
    output [31:0] W_result   ,

    //control signals
    input regwrite_i,
   
    output regwrite_o


);
    wire [31:0] ALU_result_o;
    wire [31:0] R_data_o;
    wire [31:0] pc_plus_4_o;
    wire [1:0] result_src_o;
    wire [31:0] pc_plus_another_o;

    dff_set #(.DW(32)) pc_plus_another_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(32'b0),
        .flush(1'b0),
        .stall(1'b1),
        .data_i(pc_plus_another),
        .data_o(pc_plus_another_o)
    );
    dff_set #(.DW(5)) rd_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(5'b0),
        .flush(1'b0),
        .stall(1'b1),
        .data_i(rd_i),
        .data_o(rd_o)
    );
    
    dff_set #(.DW(32)) ALU_result_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(32'b0),
        .flush(1'b0),
        .stall(1'b1),
        .data_i(ALU_result_i),
        .data_o(ALU_result_o)
    );
    dff_set #(.DW(32)) R_data_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(32'b0),
        .flush(1'b0),
        .stall(1'b1),
        .data_i(R_data_i),
        .data_o(R_data_o)
    );
    dff_set #(.DW(32)) pc_plus_4_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(1'b0),
        .stall(1'b1),
        .set_data(32'b0),
        .data_i(pc_plus_4_i),
        .data_o(pc_plus_4_o)
    );

    dff_set #(.DW(2)) result_src_dff_set (
        .clk(clk),
        .rst(rst),
        .set_data(2'b00),
        .flush(1'b0),
        .stall(1'b1),
        .data_i(result_src),
        .data_o(result_src_o)
    );

    dff_set #(.DW(1)) regwrite_dff_set (
        .clk(clk),
        .rst(rst),
        .flush(1'b0),
        .stall(1'b1),
        .set_data(1'b0),
        .data_i(regwrite_i),
        .data_o(regwrite_o)
    );
    
    //choose the result source
    mux_4to1 #(.DW(32)) mux_4to1_1 (
        .sel(result_src_o),
        .a(ALU_result_o),
        .b(R_data_o),
        .c(pc_plus_4_o),
        .d(pc_plus_another_o),
        .y(W_result)
    );

    
    
endmodule