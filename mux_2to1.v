module mux_2to1(
    input wire [31:0] a,
    input wire [31:0] b,
    input wire sel,
    output wire [31:0] y
);
    assign y = (sel == 1'b0) ? a : b;
endmodule