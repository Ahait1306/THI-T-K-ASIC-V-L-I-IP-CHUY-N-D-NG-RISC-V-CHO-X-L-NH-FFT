`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 10:34:28 AM
// Design Name: 
// Module Name: MUX3to1
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module MUX3to1(
    input [31:0] in00, // Dữ liệu từ Register File (ID/EX)
    input [31:0] in01, // Dữ liệu Forward từ tầng MEM/WB
    input [31:0] in10, // Dữ liệu Forward từ tầng EX/MEM
    input [1:0] sel,   // Tín hiệu chọn (ForwardA hoặc ForwardB)
    output reg [31:0] out 
);
always @(*) begin
        case(sel)
            2'b00: out = in00;
            2'b01: out = in01;
            2'b10: out = in10;
            default: out = in00;
        endcase
    end
endmodule
