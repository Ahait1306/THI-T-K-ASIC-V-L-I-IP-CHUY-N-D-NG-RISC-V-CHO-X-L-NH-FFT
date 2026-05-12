`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 10:33:15 AM
// Design Name: 
// Module Name: EXEMEM_Reg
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

module EXEMEM_Reg(
                input clk, rst, EXFlush,        
                input EXERegWrite_in,         
                input EXEMemRead_in,          
                input EXEMemWrite_in,         
                input EXEMemToReg_in,                             
                input EXEBranch_in, 
                input [31:0] EXEAdder_in,
                input EXEZero_in,  
                input [31:0] EXEALUResult_in,   
                input [31:0] EXERd2_in,                  
                input [4:0] EXERd_in,
                
                output reg MEMRegWrite_out,         
                output reg MEMMemRead_out,          
                output reg MEMMemWrite_out,         
                output reg MEMMemToReg_out,                              
                output reg MEMBranch_out, 
                output reg [31:0] MEMAdder_out, 
                output reg MEMZero_out,                      
                output reg [31:0] MEMALUResult_out,
                output reg [31:0] MEMRd2_out,
                output reg [4:0] MEMRd_out
);
always @(posedge clk or posedge rst)
begin
    if(rst || EXFlush) begin
         MEMRegWrite_out <= 1'b0;        
         MEMMemRead_out  <= 1'b0;          
         MEMMemWrite_out <= 1'b0;         
         MEMMemToReg_out <= 1'b0;                             
         MEMBranch_out   <= 1'b0;
         MEMZero_out     <= 1'b0;  
         MEMAdder_out    <= 32'b00;
         MEMALUResult_out <= 32'b00;
         MEMRd2_out      <= 32'b00;
         MEMRd_out       <= 5'b00;
    end else begin
         MEMRegWrite_out <= EXERegWrite_in;        
         MEMMemRead_out  <= EXEMemRead_in;          
         MEMMemWrite_out <= EXEMemWrite_in;         
         MEMMemToReg_out <= EXEMemToReg_in;                              
         MEMBranch_out   <= EXEBranch_in; 
         MEMZero_out     <= EXEZero_in;
         MEMAdder_out    <= EXEAdder_in;
         MEMALUResult_out <= EXEALUResult_in;
         MEMRd2_out      <= EXERd2_in;
         MEMRd_out       <= EXERd_in;
         end
end
endmodule
