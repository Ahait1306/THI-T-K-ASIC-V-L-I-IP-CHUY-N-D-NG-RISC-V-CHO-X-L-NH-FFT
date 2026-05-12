`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 10:33:53 AM
// Design Name: 
// Module Name: Forwarding_Unit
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

module Forwarding_Unit(
    input [4:0] IDEX_Rs1,
    input [4:0] IDEX_Rs2,
    input [4:0] EXMEM_Rd,
    input EXMEM_RegWrite,
    input [4:0] MEMWB_Rd,
    input MEMWB_RegWrite,
    
    output reg [1:0] ForwardA,
    output reg [1:0] ForwardB
);
always @(*) begin
    ForwardA = 2'b00;
    ForwardB = 2'b00;    
    // 1. EX Hazard (Ưu tiên cao nhất vì lệnh này gần lệnh hiện tại nhất)
    if (EXMEM_RegWrite && (EXMEM_Rd != 5'b00000) && (EXMEM_Rd == IDEX_Rs1)) begin
            ForwardA = 2'b10; // Forward kết quả ALU từ tầng EX/MEM
        end
    // 2. MEM Hazard (Ưu tiên thấp hơn, chỉ forward nếu không có EX Hazard)
    else if (MEMWB_RegWrite && (MEMWB_Rd != 5'b00000) && (MEMWB_Rd == IDEX_Rs1)) begin
            ForwardA = 2'b01; // Forward dữ liệu từ tầng MEM/WB
        end
    // Lặp lại logic tương tự cho ngõ vào B (Rs2)
    if (EXMEM_RegWrite && (EXMEM_Rd != 5'b00000) && (EXMEM_Rd == IDEX_Rs2)) begin
            ForwardB = 2'b10;
        end
        else if (MEMWB_RegWrite && (MEMWB_Rd != 5'b00000) && (MEMWB_Rd == IDEX_Rs2)) begin
            ForwardB = 2'b01;
        end
end
endmodule
