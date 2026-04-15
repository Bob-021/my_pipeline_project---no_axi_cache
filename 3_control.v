`include "defines.v"
module control(
    input [31:0] inst_i,
    output reg regwrite_o,
    output reg memwrite_o,
    output reg [1:0] result_src,
    output reg jump,
    output reg branch,
    output reg [3:0] alu_ctrl,
    output reg [2:0] imm_src,
    output reg alu_src,
    output reg [1:0] add

);
    wire [6:0] opcode = inst_i[6:0];
    wire [2:0] funct3 = inst_i[14:12];
    wire [6:0] funct7 = inst_i[31:25];
    
    reg [1:0] alu_op;

    always @(*) begin
        case(opcode)
            
            `INST_TYPE_I:begin
                alu_op = `ALU_arithmetic;
                alu_src = 1'b1;//immediate
                regwrite_o = 1'b1;
                memwrite_o = 1'b0;
                result_src = 2'b00;
                jump = 1'b0;
                branch = 1'b0;
                imm_src= 3'b000;
                add= 2'b00;
            end
            `INST_TYPE_L:begin
                alu_op = `ALU_load_store;
                alu_src = 1'b1;//immediate
                regwrite_o = 1'b1;
                memwrite_o = 1'b0;
                result_src = 2'b01;
                jump = 1'b0;
                branch = 1'b0;
                imm_src= 3'b000;
                 add= 2'b00;
            end
            `INST_TYPE_R_M:begin
                alu_op = `ALU_arithmetic;
                alu_src = 1'b0;//register
                regwrite_o = 1'b1;
                memwrite_o = 1'b0;
                result_src = 2'b00;
                jump = 1'b0;
                branch = 1'b0;
                imm_src = 3'b111    ;                //no imm
                 add= 2'b00;
            end
            
            `INST_TYPE_S:begin
                alu_op = `ALU_load_store;
                alu_src = 1'b1;//
                regwrite_o = 1'b0;
                memwrite_o = 1'b1;
                result_src = 2'b00;
                jump = 1'b0;
                branch = 1'b0;
                imm_src= 3'b001;
                 add= 2'b00;
            end
            `INST_TYPE_B:begin
                alu_op = `ALU_branch   ;
                alu_src = 1'b0;//
                regwrite_o = 1'b0;
                memwrite_o = 1'b0;
                result_src = 2'b00;
                jump = 1'b0;
                branch = 1'b1;
                imm_src= 3'b010;
                add = 2'b00;
            end
            `INST_JAL,`INST_JALR:begin
                alu_op = 2'b11;//no alu
                alu_src = 1'b1;//immediate
                regwrite_o = 1'b1;
                memwrite_o = 1'b0;
                result_src = 2'b10;
                jump = 1'b1;
                branch = 1'b0;
                if (opcode == `INST_JAL) begin
                    imm_src= 3'b011;
                    add= 2'b00;
                end
                else begin
                    imm_src= 3'b000;
                    add= 2'b010;
                end
            end
            `INST_LUI,`INST_AUIPC:begin
                alu_op = 2'b11;//no alu
                alu_src = 1'b1;//immediate
                regwrite_o = 1'b1;
                memwrite_o = 1'b0;
                result_src = 2'b11;
                jump = 1'b0;
                branch = 1'b0;
                imm_src= 3'b100;
                if (opcode == `INST_LUI) begin
                    add =2'b01; 
                end
                else begin
                    add =2'b00;
                end
            end
            default:begin
                alu_op = 2'b11;
                alu_src = 1'b0;//register
                regwrite_o = 1'b0;
                memwrite_o = 1'b0;
                result_src = 2'b00;
                jump = 1'b0;
                branch = 1'b0;
                imm_src= 3'b111;
                 add= 2'b00;
            end
        endcase
    end

    always @(*) begin
        case(alu_op)
            `ALU_load_store :begin
                alu_ctrl = `ALU_add;
            end
            `ALU_arithmetic:begin
                case(funct3)
                    `INST_ADD_SUB:begin
                        if (opcode == 7'b0110011) begin // R-type
                        alu_ctrl = ((funct7 == 7'b0100000)? `ALU_sub : `ALU_add);
                    end else begin // I-Type
                        alu_ctrl = `ALU_add;
                    end
                    end
                      
                    
                    `INST_SLL:begin
                        alu_ctrl = `ALU_shift_left;
                    end
                    `INST_SLT:begin
                        alu_ctrl = `ALU_set_less_than;
                    end
                    `INST_SLTU:begin
                        alu_ctrl = `ALU_set_less_than_unsigned;
                    end
                    `INST_XOR:begin
                        alu_ctrl = `ALU_xor;
                    end
                    `INST_SR:begin
                        case(funct7)
                            7'b0000000:begin
                                alu_ctrl = `ALU_shift_right;
                            end
                            7'b0100000:begin
                                alu_ctrl = `ALU_shift_right_arithmetic;
                            end
                            default:begin
                                alu_ctrl = 4'b1111;
                            end
                        endcase
                    end
                    `INST_OR:begin
                        alu_ctrl = `ALU_or;
                    end
                    `INST_AND:begin
                        alu_ctrl = `ALU_and;
                    end
                    default:begin
                        alu_ctrl = 4'b1111;
                    end
                endcase
            end
            `ALU_branch:begin
                case(funct3)
                    `INST_BEQ:begin
                        alu_ctrl = `ALU_sub;
                    end
                    `INST_BNE:begin
                        alu_ctrl = `ALU_sub;
                    end
                    `INST_BLT:begin
                        alu_ctrl = `ALU_set_less_than;
                    end
                    `INST_BGE:begin
                        alu_ctrl = `ALU_set_less_than;
                    end
                    `INST_BLTU:begin
                        alu_ctrl = `ALU_set_less_than_unsigned;
                    end
                    `INST_BGEU:begin
                        alu_ctrl = `ALU_set_less_than_unsigned;
                    end
                    default:begin
                        alu_ctrl = 4'b1111;
                    end
                endcase
            end
            default:begin
                alu_ctrl = 4'b1111;
            end
        endcase
    end




endmodule