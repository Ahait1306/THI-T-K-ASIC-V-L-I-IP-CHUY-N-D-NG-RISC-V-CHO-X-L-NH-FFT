`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 10:30:33 AM
// Design Name: 
// Module Name: IDEXE_Reg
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


module IDEXE_Reg(
                input clk, rst,         
                input IDRegWrite_in,         
                input IDMemRead_in,          
                input IDMemWrite_in,         
                input IDMemToReg_in,        
                input IDALUSrc_in,                      
                input IDBranch_in,                        
                input [1:0] IDALUOp_in,
                input [31:0] IDPC_in,
                input [31:0] IDRd1_in, IDRd2_in,
                input [31:0] IDImmGen_in,
                input [31:0] IDInstr_in,
                input [4:0] IDRd_in,
                
                input [4:0] IDRs1_in,
                input [4:0] IDRs2_in,
                
                input IDFlush,
                
                output reg EXERegWrite_out,         
                output reg EXEMemRead_out,          
                output reg EXEMemWrite_out,         
                output reg EXEMemToReg_out,        
                output reg EXEALUSrc_out,                      
                output reg EXEBranch_out,                        
                output reg [1:0] EXEALUOp_out,
                output reg [31:0] EXEPC_out,
                output reg [31:0] EXERd1_out, EXERd2_out,
                output reg [31:0] EXEImmGen_out,
                output reg [31:0] EXEInstr_out,
                output reg [4:0] EXERd_out,
                
                output reg [4:0] EXERs1_out,
                output reg [4:0] EXERs2_out
);
always @(posedge clk or posedge rst)
begin
    if(rst || IDFlush) begin
         EXERegWrite_out <= 1'b0;        
         EXEMemRead_out  <= 1'b0;          
         EXEMemWrite_out <= 1'b0;         
         EXEMemToReg_out <= 1'b0;        
         EXEALUSrc_out   <= 1'b0;                      
         EXEBranch_out   <= 1'b0; 
         EXEALUOp_out    <= 2'b0;
         EXEPC_out       <= 32'b00;
         EXERd1_out      <= 32'b00;
         EXERd2_out       <= 32'b00;
         EXEImmGen_out   <= 32'b00;
         EXEInstr_out    <= 32'b00;
         EXERd_out       <= 5'b00;
         EXERs1_out      <= 5'b00;
         EXERs2_out      <= 5'b00;
     end else begin
         EXERegWrite_out <= IDRegWrite_in;        
         EXEMemRead_out  <= IDMemRead_in;          
         EXEMemWrite_out <= IDMemWrite_in;         
         EXEMemToReg_out <= IDMemToReg_in;        
         EXEALUSrc_out   <= IDALUSrc_in;                      
         EXEBranch_out   <= IDBranch_in; 
         EXEALUOp_out    <= IDALUOp_in;
         EXEPC_out       <= IDPC_in;
         EXERd1_out      <= IDRd1_in;
         EXERd2_out       <= IDRd2_in;
         EXEImmGen_out   <= IDImmGen_in;
         EXEInstr_out    <= IDInstr_in;
         EXERd_out       <= IDRd_in;
         EXERs1_out      <= IDRs1_in;
         EXERs2_out      <= IDRs2_in;
         end
end
endmodule
