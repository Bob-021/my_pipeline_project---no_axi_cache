`include "defines.v"
module imm_extend (
    input       [31:0] pc_inst_i,
    input       [2:0]  imm_src_i,
    output reg [31:0] imm_o
);
    always @(*) begin
        case(imm_src_i)
            3'b000: imm_o = {{20{pc_inst_i[31]}},pc_inst_i[31:20]};//I TYPE
            3'b001: imm_o = {{20{pc_inst_i[31]}},pc_inst_i[31:25],pc_inst_i[11:7]};//S TYPE
            3'b010: imm_o = {{19{pc_inst_i[31]}},pc_inst_i[31],pc_inst_i[7],pc_inst_i[30:25],pc_inst_i[11:8],1'b0};//B TYPE
            3'b011: imm_o = {{12{pc_inst_i[31]}},pc_inst_i[19:12],pc_inst_i[20],pc_inst_i[30:25],pc_inst_i[24:21],1'b0};//J TYPE
            3'b100: imm_o = {pc_inst_i[31:12],12'b0};//U TYPE
            default: imm_o = 32'b0;
        endcase
    end
endmodule