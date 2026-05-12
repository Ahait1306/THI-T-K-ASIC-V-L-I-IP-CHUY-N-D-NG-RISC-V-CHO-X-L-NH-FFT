`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 10:26:24 AM
// Design Name: 
// Module Name: pc_mux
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

module pc_mux(
    input [31:0] pc_in,       
    input [31:0] pc_branch,  // Nhảy do Branch/Jump
    input [1:0] pc_select,   // Đổi thành 2 bit 
    input [31:0] pc_trap,    // Nhảy do Exception (Ví dụ: 32'h1C090000)
    input [31:0] pc_return,  //2'b11: PC quay về từ Handler (SEPC)  
    output reg[31:0] pc_out  
);
   always @(*) begin
        case (pc_select)
            2'b00: pc_out = pc_in;
            2'b01: pc_out = pc_branch;
            2'b10: pc_out = pc_trap;
            2'b11: pc_out = pc_return;
            default: pc_out = pc_in;
        endcase
    end

endmodule
