module reader (
    input [31:0] mem_data, // 从 memory 读取的数据
    input [3:0] be_mask,   // 字节使能
    input [2:0] f3,        // 功能码（决定 load 类型）
    
    output reg [31:0] wb_data, // 处理后的数据
    output reg valid           // 数据有效信号
); 

// **符号扩展信号**
wire sign_extend;
assign sign_extend = ~f3[2];

// **掩码数据 & 对齐数据**
reg [31:0] masked_data;
reg [31:0] raw_data;
integer i;
// **应用掩码**
always @(*) begin
    
    for (i = 0; i < 4; i = i + 1) begin
        if (be_mask[i]) begin
            masked_data[(i*8) +: 8] = mem_data[(i*8) +: 8];
        end else begin
            masked_data[(i*8) +: 8] = 8'h00;
        end
    end
end

// **数据对齐（移位）**
always @(*) begin
    case (f3)
        3'b010: raw_data = masked_data; // **LW**
        
        3'b000, 3'b100: begin // **LB, LBU**
            case (be_mask)
                4'b0001: raw_data = masked_data;
                4'b0010: raw_data = masked_data >> 8;
                4'b0100: raw_data = masked_data >> 16;
                4'b1000: raw_data = masked_data >> 24;
                default: raw_data = 32'd0;
            endcase
        end

        3'b001, 3'b101: begin // **LH, LHU**
            case (be_mask)
                4'b0011: raw_data = masked_data;
                4'b1100: raw_data = masked_data >> 16;
                default: raw_data = 32'd0;
            endcase
        end

        default: raw_data = 32'd0;
    endcase
end

// **符号扩展**
always @(*) begin
    case (f3)
        3'b010: wb_data = raw_data; // **LW**
        
        3'b000, 3'b100: wb_data = sign_extend ? {{24{raw_data[7]}}, raw_data[7:0]} : raw_data; // **LB, LBU**
        
        3'b001, 3'b101: wb_data = sign_extend ? {{16{raw_data[15]}}, raw_data[15:0]} : raw_data; // **LH, LHU**
        
        default: wb_data = 32'd0;
    endcase
    
    valid = |be_mask; // 如果任何字节被使能，则数据有效
end

endmodule
