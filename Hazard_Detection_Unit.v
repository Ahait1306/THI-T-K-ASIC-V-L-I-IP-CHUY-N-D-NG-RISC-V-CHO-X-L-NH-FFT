`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 11:11:21 AM
// Design Name: 
// Module Name: Hazard_Detection_Unit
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


module Hazard_Detection_Unit(
    input IDEX_MemRead,          // Tín hiệu MemRead của lệnh đang ở tầng EX
    input [4:0] IDEX_Rd,         // Thanh ghi đích (Rd) của lệnh đang ở tầng EX
    input [4:0] IFID_Rs1,        // Thanh ghi nguồn 1 (Rs1) của lệnh đang ở tầng ID
    input [4:0] IFID_Rs2,        // Thanh ghi nguồn 2 (Rs2) của lệnh đang ở tầng ID
    
    output reg PCWrite,          // Tín hiệu cho phép cập nhật Program Counter
    output reg IFIDWrite,        // Tín hiệu cho phép cập nhật thanh ghi IF/ID
    output reg Control_Mux_Sel   // Chọn: 1 = Bình thường, 0 = Chèn bong bóng (NOP)
    );
    
    always @(*) begin
        // Kiểm tra điều kiện Load-Use Hazard:
        // Nếu lệnh phía trước (ở ID/EX) là lệnh Load (MemRead = 1) 
        // VÀ thanh ghi đích (Rd) của nó trùng với Rs1 hoặc Rs2 của lệnh hiện tại (ở IF/ID)
        if (IDEX_MemRead && ((IDEX_Rd == IFID_Rs1) || (IDEX_Rd == IFID_Rs2))) begin
            // KÍCH HOẠT STALL (Đóng băng pipeline)
            PCWrite = 1'b0;         // Dừng PC, không nạp lệnh mới
            IFIDWrite = 1'b0;       // Dừng thanh ghi IF/ID, giữ nguyên lệnh hiện tại ở ID
            Control_Mux_Sel = 1'b0; // Ép toàn bộ tín hiệu Control thành 0 (biến thành lệnh NOP đưa vào EX)
        end else begin
            // HOẠT ĐỘNG BÌNH THƯỜNG
            PCWrite = 1'b1;
            IFIDWrite = 1'b1;
            Control_Mux_Sel = 1'b1;
        end
    end
endmodule
