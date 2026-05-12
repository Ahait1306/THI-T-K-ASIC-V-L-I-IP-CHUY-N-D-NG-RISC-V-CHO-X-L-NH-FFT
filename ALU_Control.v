`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 10:35:02 AM
// Design Name: 
// Module Name: ALU_Control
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

module ALU_Control(        
    input [2:0] funct3,         
    input [6:0] funct7,        
    input [1:0] ALUOp,          
    output reg [3:0] ALUcontrol_Out 
);

    always @(*) begin
        case (ALUOp)
            2'b00: ALUcontrol_Out = 4'b0000; // Load/Store -> Luôn là phép ADD để tính địa chỉ RAM
            
            2'b11: begin // Nhóm lệnh rẽ nhánh (Branch)
                case (funct3)
                    3'b000: ALUcontrol_Out = 4'b1010; // BEQ  (==)
                    3'b001: ALUcontrol_Out = 4'b1011; // BNE  (!=)
                    3'b100: ALUcontrol_Out = 4'b1100; // BLT  (< có dấu)
                    3'b101: ALUcontrol_Out = 4'b1101; // BGE  (>= có dấu)
                    3'b110: ALUcontrol_Out = 4'b1110; // BLTU (< không dấu)
                    3'b111: ALUcontrol_Out = 4'b1111; // BGEU (>= không dấu)
                    default: ALUcontrol_Out = 4'b0000;
                endcase
            end
            
            2'b10: begin // Nhóm lệnh R-type và I-type
                // Sử dụng bit funct7[5] và funct3 để phân biệt các lệnh
                case ({funct7[5], funct3})
                    4'b0_000: ALUcontrol_Out = 4'b0000; // ADD / ADDI
                    4'b1_000: ALUcontrol_Out = 4'b0001; // SUB
                    4'b0_111: ALUcontrol_Out = 4'b0010; // AND / ANDI
                    4'b0_110: ALUcontrol_Out = 4'b0011; // OR / ORI
                    4'b0_100: ALUcontrol_Out = 4'b0100; // XOR / XORI
                    4'b0_001: ALUcontrol_Out = 4'b0101; // SLL / SLLI
                    4'b0_101: ALUcontrol_Out = 4'b0110; // SRL / SRLI
                    4'b1_101: ALUcontrol_Out = 4'b0111; // SRA / SRAI
                    4'b0_010: ALUcontrol_Out = 4'b1000; // SLT / SLTI
                    4'b0_011: ALUcontrol_Out = 4'b1001; // SLTU / SLTUI (Thêm So sánh không dấu)
                    default: ALUcontrol_Out = 4'b0000;
                endcase
            end
            
            default: ALUcontrol_Out = 4'b0000;
        endcase
    end

endmodule
