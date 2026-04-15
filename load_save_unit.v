`include "defines.v"
module load_save_unit(
    input [2:0] funct3,
    input [31:0] alu_result_addr,
    input [31:0] regs_data,
    output reg [31:0] data,
    output reg [3:0] byte_enable
);
    wire [1:0] byte_offset;
    assign byte_offset = alu_result_addr[1:0];

    always @(*) begin
        case(funct3)
        `INST_LB,`INST_LBU,`INST_SB:begin
            case (byte_offset)
                2'b00: begin
                    byte_enable = 4'b0001;
                    data = (regs_data & 32'h000000FF);
                end
                2'b01: begin 
                    byte_enable = 4'b0010;
                    data = (regs_data & 32'h000000FF) << 8;
                end
                2'b10: begin 
                    byte_enable = 4'b0100;
                    data = (regs_data & 32'h000000FF) << 16;
                end
                2'b11: begin 
                    byte_enable = 4'b1000;
                    data = (regs_data & 32'h000000FF) << 24;
                end
                default:begin byte_enable = 4'b0000;
                        data = 32'b0; // default case
                end
            endcase
        end
        `INST_SH,`INST_LH,`INST_LHU : begin // SH, LH, LHU
            case (byte_offset)
                2'b00: begin 
                    byte_enable = 4'b0011;
                    data = (regs_data & 32'h0000FFFF);
                end
                2'b10: begin
                    byte_enable = 4'b1100;
                    data = (regs_data & 32'h0000FFFF) << 16;
                end
                default: begin byte_enable = 4'b0000;
                data = 32'b0; // default case
                end
            endcase
        end
        `INST_SW,`INST_LW: begin // SW 
            byte_enable = (byte_offset == 2'b00) ? 4'b1111 : 4'b0000;
            data = regs_data;
        end
        default: begin
            byte_enable = 4'b0000;
            data = 32'b0; // default case
        end
        endcase
    end












endmodule