`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 10:36:43 AM
// Design Name: 
// Module Name: MEMWB_Reg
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

module MEMWB_Reg(
    input clk, rst,         
                input MEMRegWrite_in,                            
                input MEMMemToReg_in, 
                input [31:0] MEMRead_data_in, 
                input [31:0] MEMAddress_in,                                           
                input [4:0] MEMRd_in,
                
                output reg WBRegWrite_out,                 
                output reg WBMemToReg_out,                              
                output reg [31:0] WBRead_data_out, 
                output reg [31:0] WBAddress_out,                                           
                output reg [4:0] WBRd_out
);
always @(posedge clk or posedge rst)
begin
    if(rst) begin
         WBRegWrite_out  <= 1'b0;        
         WBMemToReg_out  <= 1'b0;          
         WBRead_data_out <= 32'b00;         
         WBAddress_out   <= 32'b00;                             
         WBRd_out        <= 5'b00;
    end else begin
         WBRegWrite_out  <= MEMRegWrite_in;        
         WBMemToReg_out  <= MEMMemToReg_in;          
         WBRead_data_out <= MEMRead_data_in;         
         WBAddress_out   <= MEMAddress_in;                             
         WBRd_out        <= MEMRd_in;
         end
end
endmodule
