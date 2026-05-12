`timescale 1ns / 1ps

module tb_Forwarding_Unit();

    // 1. Khai báo các biến kết nối với module (Inputs dạng reg, Outputs dạng wire)
    reg [4:0] IDEX_Rs1;
    reg [4:0] IDEX_Rs2;
    reg [4:0] EXMEM_Rd;
    reg EXMEM_RegWrite;
    reg [4:0] MEMWB_Rd;
    reg MEMWB_RegWrite;
    
    wire [1:0] ForwardA;
    wire [1:0] ForwardB;

    // 2. Khởi tạo module cần test (Device Under Test - DUT)
    Forwarding_Unit dut (
        .IDEX_Rs1(IDEX_Rs1),
        .IDEX_Rs2(IDEX_Rs2),
        .EXMEM_Rd(EXMEM_Rd),
        .EXMEM_RegWrite(EXMEM_RegWrite),
        .MEMWB_Rd(MEMWB_Rd),
        .MEMWB_RegWrite(MEMWB_RegWrite),
        .ForwardA(ForwardA),
        .ForwardB(ForwardB)
    );

    // 3. Kịch bản test (Test stimulus)
    initial begin
        // Khởi tạo trạng thái ban đầu (Không có Hazard)
        $display("Bắt đầu mô phỏng khối Forwarding Unit...\n");
        IDEX_Rs1 = 5'd0; IDEX_Rs2 = 5'd0;
        EXMEM_Rd = 5'd0; EXMEM_RegWrite = 0;
        MEMWB_Rd = 5'd0; MEMWB_RegWrite = 0;
        #10; // Đợi 10ns

        // ---------------------------------------------------------
        // Kịch bản 1: Không có Hazard
        // Lệnh ID/EX dùng x1, x2. Các lệnh trước ghi vào x3, x4.
        // Kỳ vọng: ForwardA = 00, ForwardB = 00
        // ---------------------------------------------------------
        IDEX_Rs1 = 5'd1; IDEX_Rs2 = 5'd2;
        EXMEM_Rd = 5'd3; EXMEM_RegWrite = 1;
        MEMWB_Rd = 5'd4; MEMWB_RegWrite = 1;
        #10;
        $display("Test 1 (No Hazard): ForwardA=%b, ForwardB=%b", ForwardA, ForwardB);

        // ---------------------------------------------------------
        // Kịch bản 2: EX Hazard trên Rs1
        // Lệnh ID/EX dùng x5 (Rs1). Lệnh ngay trước (EX/MEM) cũng ghi vào x5.
        // Kỳ vọng: ForwardA = 10, ForwardB = 00
        // ---------------------------------------------------------
        IDEX_Rs1 = 5'd5; IDEX_Rs2 = 5'd2;
        EXMEM_Rd = 5'd5; EXMEM_RegWrite = 1; 
        MEMWB_Rd = 5'd4; MEMWB_RegWrite = 0;
        #10;
        $display("Test 2 (EX Hazard - Rs1): ForwardA=%b, ForwardB=%b", ForwardA, ForwardB);

        // ---------------------------------------------------------
        // Kịch bản 3: MEM Hazard trên Rs2
        // Lệnh ID/EX dùng x8 (Rs2). Lệnh cách đó 2 bước (MEM/WB) ghi vào x8.
        // Kỳ vọng: ForwardA = 00, ForwardB = 01
        // ---------------------------------------------------------
        IDEX_Rs1 = 5'd1; IDEX_Rs2 = 5'd8;
        EXMEM_Rd = 5'd3; EXMEM_RegWrite = 0;
        MEMWB_Rd = 5'd8; MEMWB_RegWrite = 1;
        #10;
        $display("Test 3 (MEM Hazard - Rs2): ForwardA=%b, ForwardB=%b", ForwardA, ForwardB);

        // ---------------------------------------------------------
        // Kịch bản 4: Hazard kép (EX Hazard ưu tiên hơn MEM Hazard)
        // Lệnh ID/EX dùng x10 (Rs1). CẢ 2 lệnh trước (EX/MEM và MEM/WB) đều ghi vào x10.
        // Mạch phải ưu tiên lấy dữ liệu mới nhất từ EX/MEM.
        // Kỳ vọng: ForwardA = 10, ForwardB = 00
        // ---------------------------------------------------------
        IDEX_Rs1 = 5'd10; IDEX_Rs2 = 5'd2;
        EXMEM_Rd = 5'd10; EXMEM_RegWrite = 1;
        MEMWB_Rd = 5'd10; MEMWB_RegWrite = 1;
        #10;
        $display("Test 4 (Double Hazard - Priority): ForwardA=%b, ForwardB=%b", ForwardA, ForwardB);

        // ---------------------------------------------------------
        // Kịch bản 5: Không forward cho thanh ghi x0 (Zero Register)
        // Lệnh ID/EX dùng x0. Lệnh trước ghi vào x0 (dù x0 luôn bằng 0).
        // Kỳ vọng: ForwardA = 00, ForwardB = 00
        // ---------------------------------------------------------
        IDEX_Rs1 = 5'd0; IDEX_Rs2 = 5'd0;
        EXMEM_Rd = 5'd0; EXMEM_RegWrite = 1;
        MEMWB_Rd = 5'd0; MEMWB_RegWrite = 1;
        #10;
        $display("Test 5 (x0 Hazard ignored): ForwardA=%b, ForwardB=%b", ForwardA, ForwardB);

        $display("\nKết thúc mô phỏng.");
        $finish; // Dừng mô phỏng
    end

endmodule