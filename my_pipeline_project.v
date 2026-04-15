module my_pipeline_project(
    input wire clk,
    input wire rst,
    input wire [31:0] inst_i,
    input wire [31:0] mem_read_data_i,
    output wire [31:0] core_alu_result,
    output wire [31:0] core_write_data,
    output wire        core_mem_write,
    output wire [2:0]  funct3,
    
    output wire [31:0] pc_addr_o,
    output wire flush
);
    

    //pc unit
    wire pc_scr;
    wire [31:0] pc_0;//pc+4
    wire [31:0] pc_1;//pc_target
    wire [31:0] pc_addr_to_inst;
    wire [31:0] pc_addr;
    

    assign pc_addr_o = pc_addr_to_inst;
    
     //fetch unit
    wire [31:0] fetch_inst_o;
    wire [31:0] fetch_inst_addr_o;
    wire [31:0] fetch_pc_plus_4_o;

     //control unit
    wire       ctrl_regwrite_o;
    wire       ctrl_memwrite_o;
    wire [1:0] ctrl_result_src;
    wire       ctrl_jump; 
    wire       ctrl_branch;
    wire [3:0] ctrl_alu_ctrl;
    wire [2:0] ctrl_imm_src;
    wire       ctrl_alu_src;  
    wire [1:0] ctrl_add;

    //decoder unit
    wire [31:0] decoder2execute_pc_addr_o;
    wire [31:0] decoder2execute_pc_inst_o;
    wire [31:0] decoder2execute_pc_plus_4_o;
    wire [4:0]  decoder2execute_rd_o;
    wire [31:0] decoder2execute_regs_R_data1;
    wire [31:0] decoder2execute_regs_R_data2;
    wire [31:0] decoder2execute_imm_o;
    wire       decoder2execute_regwrite_o;
    wire       decoder2execute_memwrite_o;
    wire [1:0]  decoder2execute_result_src_o;
    wire       decoder2execute_jump_o;
    wire       decoder2execute_branch_o;
    wire [3:0]  decoder2execute_alu_ctrl_o;
    wire [2:0]  decoder2execute_imm_src_o;
    wire       decoder2execute_alu_src_o;

    //imm extend unit
    wire [31:0] imm_extend_o;

     //regs unit
    wire [31:0] regs_W_data;
    wire [4:0]  regs_W_addr;
    wire [31:0] regs_R_data1;
    wire [31:0] regs_R_data2;
    wire        regs_W_en;
 
    //execute unit
    wire [31:0] ex_write_data;
    wire [31:0] ex_alu_result;

    //ex2data_mem unit
    wire [31:0] ex2data_mem_pc_plus_another_o;
    wire [31:0] ex2data_mem_alu_result_o;
    wire [31:0] ex2data_mem_write_data_o;
    wire [31:0] ex2data_mem_pc_plus_4_o;
    wire [4:0]  ex2data_mem_rd_o;
    wire        ex2data_mem_regwrite_o;
    wire        ex2data_mem_memwrite_o;
    wire [1:0]  ex2data_mem_result_src_o;

    //data2regs unit
    
    //hazard unit
    wire [1:0] hazard_forward_A;
    wire [1:0] hazard_forward_B;
    wire [4:0] hazard_rs1_ex_o;
    wire [4:0] hazard_rs2_ex_o;
    wire [4:0] hazard_rs1_dec_o;
    wire [4:0]  hazard_rs2_dec_o;
    wire       hazard_stall_fetch_stage;
    wire       hazard_stall_dec_stage  ;
    wire       hazard_flush_ex_stage   ;
    wire       hazard_flush_dec_stage   ;
    assign flush = hazard_flush_dec_stage;

    assign core_alu_result = ex2data_mem_alu_result_o;
    assign core_write_data = ex2data_mem_write_data_o;
    assign core_mem_write  = ex2data_mem_memwrite_o;
    program_counter  inst_program_counter (
    .clk               (clk),
    .rst               (rst),
    // .pc_flush          (hazard_flush_dec_stage),
    .pc_plus_4         (pc_0),
    .pc_target         (pc_1),
    .pc_scr            (pc_scr),
    .pc_stall          (hazard_stall_fetch_stage),
    .pc_out            (pc_addr),
    .pc_out_reg        (pc_addr_to_inst)

);
    pc_plus_4_unit  inst_pc_plus_4_unit (
    .pc_i              (pc_addr),
    //.pc_flush          (hazard_flush_dec_stage),
    .pc_scr            (pc_scr),
    .pc_target         (pc_1),
    .pc_plus_4_o       (pc_0),
    .clk(clk),
    .rst(rst)
    
);

   
    fetch  inst_fetch (
    .clk               (clk),
    .rst               (rst),
    .inst_i            (inst_i),
    .inst_addr_i       (pc_addr),
    .pc_plus_4_i       (pc_0),
    .inst_o            (fetch_inst_o),
    .fetch_stall_i     (hazard_stall_dec_stage),
    .fetch_flush_i     (hazard_flush_dec_stage),
    .inst_addr_o       (fetch_inst_addr_o),
    .pc_plus_4_o       (fetch_pc_plus_4_o),
    .fetch_rs1         (hazard_rs1_dec_o),
    .fetch_rs2         (hazard_rs2_dec_o)
);
   
    control  inst_control (
    .inst_i            (fetch_inst_o),
    .regwrite_o        (ctrl_regwrite_o),
    .memwrite_o        (ctrl_memwrite_o),
    .result_src        (ctrl_result_src),
    .jump              (ctrl_jump),
    .branch            (ctrl_branch),
    .alu_ctrl          (ctrl_alu_ctrl),
    .imm_src           (ctrl_imm_src),
    .alu_src           (ctrl_alu_src),
    .add               (ctrl_add)
);
    
    wire [1:0] decoder2execute_add_o;
    decoder2execute  inst_decoder2execute (
    .clk               (clk),
    .rst               (rst),
    .d2e_flush_i       (hazard_flush_ex_stage),
    .pc_plus_4_i       (fetch_pc_plus_4_o),
    .pc_addr_i         (fetch_inst_addr_o),
    .pc_inst_i         (fetch_inst_o),
    .R_data1_i         (regs_R_data1),
    .R_data2_i         (regs_R_data2),
    .imm_i             (imm_extend_o),
    .pc_addr_o         (decoder2execute_pc_addr_o),
    .pc_inst_o         (decoder2execute_pc_inst_o),
    .pc_plus_4_o       (decoder2execute_pc_plus_4_o),
    .rd_o              (decoder2execute_rd_o),
    .R_data1_o         (decoder2execute_regs_R_data1),
    .R_data2_o         (decoder2execute_regs_R_data2),
    .imm_o             (decoder2execute_imm_o),
    .regwrite_i        (ctrl_regwrite_o),
    .memwrite_i        (ctrl_memwrite_o),
    .result_src_i      (ctrl_result_src),
    .jump_i            (ctrl_jump),
    .branch_i          (ctrl_branch),
    .alu_ctrl_i        (ctrl_alu_ctrl),
    .imm_src_i         (ctrl_imm_src),
    .alu_src_i         (ctrl_alu_src),
    .add_i             (ctrl_add),
    .add_o             (decoder2execute_add_o),
    .regwrite_o        (decoder2execute_regwrite_o),
    .memwrite_o        (decoder2execute_memwrite_o),
    .result_src_o      (decoder2execute_result_src_o),
    .jump_o            (decoder2execute_jump_o),
    .branch_o          (decoder2execute_branch_o),
    .alu_ctrl_o        (decoder2execute_alu_ctrl_o),
    .imm_src_o         (decoder2execute_imm_src_o),
    .alu_src_o         (decoder2execute_alu_src_o),
    .rs1_o             (hazard_rs1_ex_o),
    .rs2_o             (hazard_rs2_ex_o)
);

    
    imm_extend  inst_imm_extend (
    .pc_inst_i         (fetch_inst_o),
    .imm_src_i         (ctrl_imm_src),
    .imm_o             (imm_extend_o)
);

   
    regs  inst_regs (
    .clk               (clk),
    .rst               (rst),
    .inst_i            (fetch_inst_o),
    .W_data            (regs_W_data),
    .W_addr            (regs_W_addr),
    .R_data1           (regs_R_data1),
    .R_data2           (regs_R_data2),
    .W_en              (regs_W_en)
);
    wire [31:0] ex_forwarded_data_mem1;
    wire [31:0] ex_forwarded_data_mem2;
    wire [31:0] ex_inst_o;
    ex  inst_ex (
        // .clk            (clk),
    .forwarded_data_mem1(ex_forwarded_data_mem1),
    .forwarded_data_mem2(ex_forwarded_data_mem2),
    .inst_i             (decoder2execute_pc_inst_o),
    .inst_o             (ex_inst_o),
    .regs_write_data    (regs_W_data),
    .forward_A          (hazard_forward_A),
    .forward_B         (hazard_forward_B),
    .R_data1           (decoder2execute_regs_R_data1),
    .R_data2           (decoder2execute_regs_R_data2),
    .imm               (decoder2execute_imm_o),
    .pc_addr           (decoder2execute_pc_addr_o),
    .alu_src           (decoder2execute_alu_src_o),
    .alu_ctrl          (decoder2execute_alu_ctrl_o),
    .branch            (decoder2execute_branch_o),
    .jump              (decoder2execute_jump_o),
    .add               (decoder2execute_add_o),
    .pc_scr            (pc_scr),
    .pc_target         (pc_1),
    .write_data        (ex_write_data),
    .alu_result        (ex_alu_result)
);
   
    
    ex2data_mem  inst_ex2data_mem (
    .clk                (clk),
    .rst                (rst),
    .pc_inst_i          (ex_inst_o),
    .alu_result_i       (ex_alu_result),
    .write_data_i       (ex_write_data),
    .pc_plus_4_i        (decoder2execute_pc_plus_4_o),
    .pc_target_i        (pc_1),
    .rd_i               (decoder2execute_rd_o),
    .forward_ex1         (ex_forwarded_data_mem1),
    .forward_ex2         (ex_forwarded_data_mem2),
    .pc_plus_another_o  (ex2data_mem_pc_plus_another_o),
    .alu_result_o       (ex2data_mem_alu_result_o),
    .write_data_o       (ex2data_mem_write_data_o),
    .pc_plus_4_o        (ex2data_mem_pc_plus_4_o),
    .rd_o               (ex2data_mem_rd_o),
    .regwrite_i         (decoder2execute_regwrite_o),
    .memwrite_i         (decoder2execute_memwrite_o),
    .result_src_i       (decoder2execute_result_src_o),
    .regwrite_o         (ex2data_mem_regwrite_o),
    .memwrite_o         (ex2data_mem_memwrite_o),
    .funct3_o           (funct3),
    .result_src_o       (ex2data_mem_result_src_o)

);
    
    data2regs  inst_data2regs (
    .clk               (clk),
    .rst               (rst),
    .result_src        (ex2data_mem_result_src_o),
    .ALU_result_i      (ex2data_mem_alu_result_o),
    .R_data_i          (mem_read_data_i),
    .pc_plus_4_i       (ex2data_mem_pc_plus_4_o),
    .pc_plus_another   (ex2data_mem_pc_plus_another_o),
    .rd_i              (ex2data_mem_rd_o),
    .rd_o              (regs_W_addr),
    .W_result          (regs_W_data),
    .regwrite_i        (ex2data_mem_regwrite_o),
    .regwrite_o        (regs_W_en)
   
);

    

    hazard_unit  inst_hazard_unit (
        // .clk                        (clk),
    .regs_write_writeback_stage  (regs_W_en),
    .regs_write_mem_stage        (ex2data_mem_regwrite_o),
    .rs1_ex_stage                (hazard_rs1_ex_o),
    .rs2_ex_stage                (hazard_rs2_ex_o),
    .rs1_dec_stage               (hazard_rs1_dec_o),
    .rs2_dec_stage               (hazard_rs2_dec_o),
    .result_src_ex_stage         (decoder2execute_result_src_o),
    .ex_pc_src                   (pc_scr), 
    .rd_ex_stage                 (decoder2execute_rd_o),
    .rd_writeback_stage          (regs_W_addr),
    .rd_mem_stage                (ex2data_mem_rd_o),
    .stall_fetch_stage           (hazard_stall_fetch_stage),
    .stall_dec_stage             (hazard_stall_dec_stage  ),
    .flush_ex_stage              (hazard_flush_ex_stage   ),
    .flush_dec_stage             (hazard_flush_dec_stage   ),
    .forward_A                   (hazard_forward_A),
    .forward_B                   (hazard_forward_B)
);


endmodule