// module data_mem(
//     input         clk,
//     input         rst,
//     input         W_enable,
//     input  [31:0] W_data,
//     input  [31:0] alu_result,
//     output reg [31:0] R_data_o
// );
//     reg [31:0] data_mem [0:4096];

//     always @(posedge clk) begin
//         if (rst==1'b0) begin
//             R_data_o <= 32'h0;
//         end
//         else if (W_enable) begin
//             data_mem[alu_result] <= W_data;
//         end
//         else begin
//             R_data_o <= data_mem[alu_result];
//         end
//     end
// endmodule




module data_mem #(
    parameter WORDS = 4096      // 32-bit word 数量
    // parameter data_mem_init = ""  // 允许初始化文�?
) (
    input clk,                    // 时钟信号
    input [31:0] alu_result,       // 32 位地�? (字对�?)
    input [31:0] W_data,           // 32 位写入数�?
           
    input W_enable,                // 写入使能
    input rst,                     // 复位信号（低电平有效�?
    input [2:0] funct3,            // 功能码（决定 load 类型�?
    
    output reg [31:0] R_data_final // �?终读取的数据
);

// **定义存储�? (32-bit * WORDS)**
reg [31:0] data_mem [0:WORDS-1];

// **内存初始�?**
// initial begin
//     if (data_mem_init != "") begin
//         $readmemh(data_mem_init, data_mem); // �? HEX 文件加载数据
//     end
// end

wire [31:0] write_data; // 真正写入数据
wire [3:0] byte_enable;// 4-bit 字节使能
reg [31:0] R_data_o;   // 直接从内存读取的数据
wire valid;             // 读取数据是否有效
wire [31:0] wb_data;    // reader 处理后的�?终数�?

// **加载/存储单元**
load_save_unit inst_load_save_unit (
    .funct3(funct3),
    .alu_result_addr(alu_result),
    .regs_data(W_data),
    .data(write_data),
    .byte_enable(byte_enable)
);

integer i;
reg [31:0] temp_data;
// **复位 & 写入逻辑**
always @(posedge clk) begin
    if (!rst) begin
        for (i = 0; i < WORDS; i = i + 1) begin
            // data_mem[i] <= 32'd0; // 复位时清�?
        end
    end else if (W_enable) begin
        // if (alu_result[1:0] != 2'b00) begin
        //     $display("非对齐地�?", alu_result);
        // end 
        
        // else begin
        //     // **按字节写�?**
        //     for (i = 0; i < 4; i = i + 1) begin
        //         if (byte_enable[i]) begin
        //             data_mem[alu_result[31:2]][(i*8) +: 8] <= write_data[(i*8) +: 8];
        //         end
        //     end
        // end
        
            temp_data = data_mem[alu_result[13:2]]; // 先取出原始数据

            for (i = 0; i < 4; i = i + 1) begin
                if (byte_enable[i]) begin
                    temp_data[(i*8) +: 8] = write_data[(i*8) +: 8]; // 修改部分字节
                end
            end

            data_mem[alu_result[13:2]] <= temp_data; // 写回整个 32-bit 数据
    end
end

// **读取逻辑（同步读取）**
always @(*) begin
    R_data_o = data_mem[alu_result[13:2]]; // 直接读取内存
end

// **实例�? reader**
reader inst_reader (
    .mem_data(R_data_o),  // 传入 memory 读出的数�?
    .be_mask(byte_enable), // 传入字节使能信号
    .f3(funct3),          // 传入指令�? funct3
    .wb_data(wb_data),    // 读取后的数据
    .valid(valid)         // 读取是否有效
);

// **�?终输�?**
always @(*) begin
    if (valid) begin
        R_data_final = wb_data; // 只有 valid=1 时，才更新数�?
    end
end

endmodule
