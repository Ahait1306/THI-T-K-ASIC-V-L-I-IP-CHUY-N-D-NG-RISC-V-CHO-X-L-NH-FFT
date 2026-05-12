`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2026 10:32:39 AM
// Design Name: 
// Module Name: ALU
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

module ALU(
    input [31:0] A,             
    input [31:0] B,            
    input [3:0] ALUcontrol_In,          
    output reg [31:0] Result,   
    output reg Zero             
);

    always @(*) begin
        // Tính toán Result cho các lệnh số học/logic
        case (ALUcontrol_In)
            4'b0000: Result = A + B;                                  // ADD
            4'b0001: Result = A - B;                                  // SUB
            4'b0010: Result = A & B;                                  // AND
            4'b0011: Result = A | B;                                  // OR
            4'b0100: Result = A ^ B;                                  // XOR
            4'b0101: Result = A << B[4:0];                            // SLL
            4'b0110: Result = A >> B[4:0];                            // SRL
            4'b0111: Result = $signed(A) >>> B[4:0];                  // SRA
            4'b1000: Result = ($signed(A) < $signed(B)) ? 32'b1 : 32'b0; // SLT
            4'b1001: Result = (A < B) ? 32'b1 : 32'b0;                // SLTU
            default: Result = 32'b0;
        endcase

        // Tính toán cờ Zero (Đóng vai trò là Branch_Taken cho lệnh nhánh)
        if (ALUcontrol_In == 4'b1010)      Zero = (A == B) ? 1'b1 : 1'b0;                      // BEQ
        else if (ALUcontrol_In == 4'b1011) Zero = (A != B) ? 1'b1 : 1'b0;                      // BNE
        else if (ALUcontrol_In == 4'b1100) Zero = ($signed(A) < $signed(B)) ? 1'b1 : 1'b0;     // BLT
        else if (ALUcontrol_In == 4'b1101) Zero = ($signed(A) >= $signed(B)) ? 1'b1 : 1'b0;    // BGE
        else if (ALUcontrol_In == 4'b1110) Zero = (A < B) ? 1'b1 : 1'b0;                       // BLTU
        else if (ALUcontrol_In == 4'b1111) Zero = (A >= B) ? 1'b1 : 1'b0;                      // BGEU
        else                               Zero = (Result == 32'b0) ? 1'b1 : 1'b0;             // Cho các lệnh bình thường
    end

endmodule
