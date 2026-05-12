`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/03/2026 12:31:06 PM
// Design Name: 
// Module Name: Exception_Register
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


module Exception_Register(
    input clk, rst,
    input Exception_Flag,          // Tín hiệu báo có lỗi (từ Control hoặc ALU)
    input [31:0] Faulting_PC,      // PC của lệnh gây lỗi (từ tầng ID/EX)
    input [31:0] Exception_Cause,  // Mã lỗi (VD: 0 = Illegal Opcode, 1 = ALU Overflow)
    
    output reg [31:0] SEPC,
    output reg [31:0] SCAUSE
);
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            SEPC <= 32'b0;
            SCAUSE <= 32'b0;
        end else if (Exception_Flag) begin
            SEPC <= Faulting_PC;        // Lưu PC của lệnh bị lỗi
            SCAUSE <= Exception_Cause;  // Lưu nguyên nhân
        end
    end
endmodule