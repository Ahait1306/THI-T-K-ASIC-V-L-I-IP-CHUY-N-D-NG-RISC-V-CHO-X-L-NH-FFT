`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 10:28:26 AM
// Design Name: 
// Module Name: IFID_Reg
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


module IFID_Reg(clk, rst, IFPCin, IFProgMem_in, IFIDWrite, IFFlush, IDPCout, IDProgMem_out);

input clk, rst;
input [31:0] IFPCin, IFProgMem_in;
input IFIDWrite;// Tín hiệu cho phép cập nhật thanh ghi IF/ID
input IFFlush;// Xóa thanh ghi IF/ID
output reg [31:0] IDPCout, IDProgMem_out;

always @(posedge clk or posedge rst)
begin
    if (rst || IFFlush) begin
                IDPCout         <= 32'b00;
                IDProgMem_out   <= 32'b00;
            end else if (IFIDWrite) begin
                IDPCout         <= IFPCin;
                IDProgMem_out   <= IFProgMem_in;
            end
end
endmodule 
