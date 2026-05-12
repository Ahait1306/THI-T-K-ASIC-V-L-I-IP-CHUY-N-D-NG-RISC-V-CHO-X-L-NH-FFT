`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 11:35:51 AM
// Design Name: 
// Module Name: Control_MUX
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


module Control_MUX(
    input sel,
    input RegWrite_in, MemRead_in, MemWrite_in, MemToReg_in, ALUSrc_in, Branch_in,
    input [1:0] ALUOp_in,
    
    output RegWrite_out, MemRead_out, MemWrite_out, MemToReg_out, ALUSrc_out, Branch_out,
    output [1:0] ALUOp_out
    );
    
    // Nếu sel = 1 (Bình thường): Cho phép tín hiệu đi qua
    // Nếu sel = 0 (Stall): Ép tất cả về 0 (Tạo lệnh NOP)
    assign RegWrite_out = (sel) ? RegWrite_in : 1'b0;
    assign MemRead_out  = (sel) ? MemRead_in  : 1'b0;
    assign MemWrite_out = (sel) ? MemWrite_in : 1'b0;
    assign MemToReg_out = (sel) ? MemToReg_in : 1'b0;
    assign ALUSrc_out   = (sel) ? ALUSrc_in   : 1'b0;
    assign Branch_out   = (sel) ? Branch_in   : 1'b0;
    assign ALUOp_out    = (sel) ? ALUOp_in    : 2'b00;
        
endmodule
