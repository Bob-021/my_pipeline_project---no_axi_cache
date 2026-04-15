module inst_mem(
    input clk,
    input  [31:0] pc_inst_addr,
    input flush,
    output reg [31:0] pc_inst_o
    
);
    reg [31:0] inst_mem [0:4095];
//    initial begin
//        $readmemh("e:/BaiduNetdiskDownload/rsicv/phase1/phase1/tb/inst_data_ADD.txt", inst_mem);
//    end
    // integer i;
    // always @(posedge clk) begin
    //     if(flush==1)begin
    //          pc_inst_o = 32'b0;

    //     end
    //     else begin
    //         pc_inst_o = inst_mem[pc_inst_addr>>2];
    //     end
    // end
    always @(posedge clk ) begin
        
             pc_inst_o = inst_mem[pc_inst_addr>>2];
            
        end
endmodule