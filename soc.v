module soc(
    input clk,
    input rst
) ;
    wire [31:0] inst_i;
    wire [31:0] pc_addr_o;
    wire [31:0] soc_alu_result;
    wire [31:0] soc_write_data;
    wire [31:0] soc_read_data;
    wire        soc_mem_write;    
    wire flush;
    wire [2:0] funct3;

    my_pipeline_project inst_my_pipeline_project (
        .clk(clk),
        .rst(rst),
        .inst_i(inst_i),
        .core_alu_result(soc_alu_result),
        .core_write_data(soc_write_data),
        .mem_read_data_i(soc_read_data),
        .core_mem_write(soc_mem_write),
        .flush(flush),
        .funct3(funct3),
        .pc_addr_o(pc_addr_o)
    );

    inst_mem inst_inst_mem (
        .clk(clk),
        .flush(flush),
        .pc_inst_addr(pc_addr_o),
        .pc_inst_o(inst_i)
    );
//  irom inst_irom (
//  .a(pc_addr_o[13:2]),      // input wire [13 : 0] a
//  .spo(inst_i)  // output wire [31 : 0] spo
//);
//irom inst_irom (
//  .clka(clk),    // input wire clka
//  .addra(pc_addr_o[13:2]),  // input wire [11 : 0] addra
//  .douta(inst_i)  // output wire [31 : 0] douta
//);
    data_mem inst_data_mem (
        .clk(clk),
        .rst(rst),
        .alu_result(soc_alu_result),
        .W_data(soc_write_data),
        .W_enable(soc_mem_write),
        .funct3(funct3),
        .R_data_final(soc_read_data)
    );




endmodule