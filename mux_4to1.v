module mux_4to1 #(
    parameter DW = 32
) (
    input [DW-1:0] a,
    input [DW-1:0] b,
    input [DW-1:0] c,
    input [DW-1:0] d,
    input [1:0] sel,
    output reg [DW-1:0] y
);
    
    always @* begin
        case(sel)
            2'b00: y = a;
            2'b01: y = b;
            2'b10: y = c;
            2'b11: y = d;
        endcase
    end
endmodule