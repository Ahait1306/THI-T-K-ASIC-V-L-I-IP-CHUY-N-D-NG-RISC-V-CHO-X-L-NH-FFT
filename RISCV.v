`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
//..............................................RISC-V Top.................................//
module RISCV_Top(
		  input clk, rst
		); 
//....................................................................//

wire [31:0] pc_out_wire, pc_next_wire, pc_wire, decode_wire, read_data1, regtomux, 
WB_wire, branch_target, immgen_wire,muxtoAlu,read_data_wire,WB_data_wire;
wire RegWrite,ALUSrc, MemRead,MemWrite,MemToReg,Branch,Zero;

wire EXEMEMRegWrite_wire, EXEMEMMemToReg_wire, EXEMEMMemRead_wire, EXEMEMMemWrite_wire;
wire [31:0] EXEMEMALUResult_wire;
wire [31:0] EXEMEMRd2_wire, EXEMEMdecode_wire;

wire [1:0] ALUOp_wire;
wire [3:0] ALUcontrol_wire;
wire [31:0] if_id_pcwire, if_id_decode_wire, IDEXE_PC_wire;
wire [31:0] IDEXERd1_wire, IDEXERd2_wire, IDEXE_decode_wire, EXMEMAdder_wire;

wire IDEXE_RegWrite_wire, IDEXEMemRead_wire,IDEXEMemWrite_wire,IDEXEMemToReg_wire,IDEXEALUSrc_wire,                     
IDEXEBranch_wire,IDEXEInstr_wire;
wire [1:0] IDEXEALUOp_wire;
wire MEMWB_RegWrite_wire, MEMWB_MemtoReg_wire;
wire [31:0] MEMWB_ReadData_wire, MEMWB_Address_wire, IDEXEImmGen_wire;

wire EXEMEMZero_wire, EXEMEMBranch_wire;

wire [4:0] IDEXERd_wire;
wire [4:0] EXEMEMRd_wire;
wire [4:0] MEMWBRd_wire;

// Khai báo wire cũ để hứng dữ liệu đầu ra từ thanh ghi ID/EX:
wire [4:0] IDEXERs1_wire;
wire [4:0] IDEXERs2_wire;

wire [1:0] ForwardA_wire, ForwardB_wire;

// Dây dữ liệu sau khi đi qua 2 bộ Mux 3-to-1 để vào ALU
wire [31:0] alu_input_A;       // Nối thẳng vào cổng A của ALU
wire [31:0] forwarded_B_wire;  // Nối vào Mux Immediate và thanh ghi EX/MEM

// Dây từ Hazard Detection Unit
wire PCWrite_wire, IFIDWrite_wire, Control_Mux_Sel_wire;

// Dây đầu ra của Control MUX (Tín hiệu an toàn đưa vào ID/EX)
wire c_RegWrite, c_MemRead, c_MemWrite, c_MemToReg, c_ALUSrc, c_Branch;
wire [1:0] c_ALUOp;

wire PCSrc, IDFlush;
assign PCSrc = IDEXEBranch_wire & Zero; // Quyết định rẽ nhánh ngay tại tầng EX

// 1. Dây báo lỗi
wire Illegal_Instruction_wire;
wire Exception_Flag = Illegal_Instruction_wire; // Hoặc OR với cờ Overflow từ ALU

// NSau khi lấy lệnh từ if_id_decode_wire
wire Is_MRET = (if_id_decode_wire[6:0] == 7'b1110011) && 
               (if_id_decode_wire[31:20] == 12'h302);
// 2. Các cờ Flush (IF.Flush, ID.Flush, EX.Flush trên sơ đồ)
wire IF_Flush = PCSrc | Exception_Flag | Is_MRET;  // Flush IF khi rẽ nhánh HOẶC khi có lỗi
wire ID_Flush = Exception_Flag;          // Flush ID/EX
wire EX_Flush = Exception_Flag;          // Flush EX/MEM

wire [31:0] sepc_wire;
wire [31:0] scause_wire;
// 2. Logic cập nhật tín hiệu chọn PC (PC_Select)
wire [1:0] PC_Select;
assign PC_Select = Exception_Flag ? 2'b10 : // Có lỗi -> Nhảy tới 1C090000
                   Is_MRET        ? 2'b11 : // Đang gọi MRET -> Lấy SEPC
                   PCSrc          ? 2'b01 : // Branch/Jump Target
                                    2'b00;  // Bình thường: PC + 4
//....................................................................//

// Program Counter
program_counter PC(.clk(clk),.rst(rst), .PCWrite(PCWrite_wire), .pc_in(pc_wire),.pc_out(pc_out_wire));
// PC Adder
pc_adder PC_Adder(.pc_in(pc_out_wire),.pc_next(pc_next_wire));
// PC Mux
pc_mux pc_mux(.pc_in(pc_next_wire),.pc_branch(branch_target), .pc_trap(32'h1C090000), .pc_return(sepc_wire), .pc_select(PC_Select),.pc_out(pc_wire));
// Exception_Registers
Exception_Register CSR_Block(
    .clk(clk), .rst(rst),
    .Exception_Flag(Exception_Flag),
    .Faulting_PC(IDEXE_PC_wire), // Lấy PC từ thanh ghi ID/EX như trong sơ đồ
    .Exception_Cause(32'd2),     // Mã lỗi giả định (2 = Illegal Instruction)
    .SEPC(sepc_wire),
    .SCAUSE(scause_wire)
);
// Instruction Memory
Instruction_Memory Instr_Mem(.rst(rst),.clk(clk),.read_address(pc_out_wire),.instruction_out(decode_wire));

// IFID Register
IFID_Reg IFID_Reg(.clk(clk), .rst(rst), .IFFlush(IF_Flush), .IFIDWrite(IFIDWrite_wire), .IFPCin(pc_out_wire), .IFProgMem_in(decode_wire), .IDPCout(if_id_pcwire), .IDProgMem_out(if_id_decode_wire));
// Hazard Detection Unit
Hazard_Detection_Unit Hazard_Unit(
.IDEX_MemRead(IDEXEMemRead_wire),.IDEX_Rd(IDEXERd_wire), .IFID_Rs1(if_id_decode_wire[19:15]),.IFID_Rs2(if_id_decode_wire[24:20]),        
.PCWrite(PCWrite_wire),.IFIDWrite(IFIDWrite_wire),.Control_Mux_Sel(Control_Mux_Sel_wire));
// Control MUX (Chèn Bong bóng)
Control_MUX Ctrl_Mux(.sel(Control_Mux_Sel_wire),    
    // Ngõ vào là các dây nối từ main_control_unit
    .RegWrite_in(RegWrite), .MemRead_in(MemRead), .MemWrite_in(MemWrite), 
    .MemToReg_in(MemToReg), .ALUSrc_in(ALUSrc), .Branch_in(Branch), 
    .ALUOp_in(ALUOp_wire),
    
    // Ngõ ra là các dây c_xxx
    .RegWrite_out(c_RegWrite), .MemRead_out(c_MemRead), .MemWrite_out(c_MemWrite), 
    .MemToReg_out(c_MemToReg), .ALUSrc_out(c_ALUSrc), .Branch_out(c_Branch), 
    .ALUOp_out(c_ALUOp)
);
// Register File
Register_File Reg_File(.rst(rst), .clk(clk), .RegWrite(MEMWB_RegWrite_wire), .Rs1(if_id_decode_wire[19:15]), .Rs2(if_id_decode_wire[24:20]), .Rd(MEMWBRd_wire), .Write_data(WB_data_wire), .read_data1(read_data1), .read_data2(regtomux));
// Control Unit
main_control_unit Control_Unit(.opcode(if_id_decode_wire[6:0]),.RegWrite(RegWrite),.MemRead(MemRead),.MemWrite(MemWrite),.MemToReg(MemToReg),.ALUSrc(ALUSrc),.Branch(Branch),.ALUOp(ALUOp_wire), .Illegal_Instruction(Illegal_Instruction_wire));

//IDEXE Register
IDEXE_Reg IDEXE_Reg(
.clk(clk), .rst(rst),.IDRegWrite_in(c_RegWrite),.IDMemRead_in(c_MemRead),.IDMemWrite_in(c_MemWrite),         
.IDMemToReg_in(c_MemToReg),.IDALUSrc_in(c_ALUSrc),.IDBranch_in(c_Branch),.IDALUOp_in(c_ALUOp),
.IDPC_in(if_id_pcwire),.IDRd1_in(read_data1), .IDRd2_in(regtomux),.IDImmGen_in(immgen_wire),
.IDInstr_in(if_id_decode_wire),.IDRd_in(if_id_decode_wire[11:7]), .IDRs1_in(if_id_decode_wire[19:15]), .IDRs2_in(if_id_decode_wire[24:20]), .IDFlush(ID_Flush),
                
.EXERegWrite_out(IDEXE_RegWrite_wire),.EXEMemRead_out(IDEXEMemRead_wire),.EXEMemWrite_out(IDEXEMemWrite_wire),.EXEMemToReg_out(IDEXEMemToReg_wire),.EXEALUSrc_out(IDEXEALUSrc_wire),                      
.EXEBranch_out(IDEXEBranch_wire),.EXEALUOp_out(IDEXEALUOp_wire),.EXEPC_out(IDEXE_PC_wire),.EXERd1_out(IDEXERd1_wire), .EXERd2_out(IDEXERd2_wire),.EXEImmGen_out(IDEXEImmGen_wire),
.EXEInstr_out(IDEXE_decode_wire),.EXERd_out(IDEXERd_wire), .EXERs1_out(IDEXERs1_wire), .EXERs2_out(IDEXERs2_wire));
// ALU_Control
ALU_Control ALU_Control(.funct3(IDEXE_decode_wire[14:12]),.funct7(IDEXE_decode_wire[31:25]),.ALUOp(IDEXEALUOp_wire),.ALUcontrol_Out(ALUcontrol_wire));
// ALU
ALU ALU(.A(alu_input_A),.B(muxtoAlu),.ALUcontrol_In(ALUcontrol_wire),.Result(WB_wire),.Zero(Zero));
// Branch_Adder
Branch_Adder Branch_Adder(.PC(IDEXE_PC_wire), .offset(IDEXEImmGen_wire), .branch_target(branch_target));
//EXE-MEM
EXEMEM_Reg EXEMEM_Reg(
.clk(clk), .rst(rst), .EXFlush(EX_Flush),        
.EXERegWrite_in(IDEXE_RegWrite_wire),.EXEMemRead_in(IDEXEMemRead_wire), .EXEMemWrite_in(IDEXEMemWrite_wire),.EXEMemToReg_in(IDEXEMemToReg_wire),
.EXEBranch_in(IDEXEBranch_wire),.EXEAdder_in(branch_target),.EXEZero_in(Zero),.EXEALUResult_in(WB_wire),.EXERd2_in(forwarded_B_wire),.EXERd_in(IDEXERd_wire),

.MEMRegWrite_out(EXEMEMRegWrite_wire),.MEMMemRead_out(EXEMEMMemRead_wire),.MEMMemWrite_out(EXEMEMMemWrite_wire),.MEMMemToReg_out(EXEMEMMemToReg_wire), .MEMAdder_out(EXMEMAdder_wire),                     
.MEMBranch_out(EXEMEMBranch_wire),.MEMZero_out(EXEMEMZero_wire),.MEMALUResult_out(EXEMEMALUResult_wire),.MEMRd2_out(EXEMEMRd2_wire),.MEMRd_out(EXEMEMRd_wire)
);
//Forwarding unit
Forwarding_Unit Forwarding_Unit(
.IDEX_Rs1(IDEXERs1_wire), .IDEX_Rs2(IDEXERs2_wire), .EXMEM_Rd(EXEMEMRd_wire), .EXMEM_RegWrite(EXEMEMRegWrite_wire), .MEMWB_Rd(MEMWBRd_wire), .MEMWB_RegWrite(MEMWB_RegWrite_wire),
.ForwardA(ForwardA_wire), .ForwardB(ForwardB_wire)
);
//MUX3to1
MUX3to1 Mux_ForwardA(
    .in00(IDEXERd1_wire),           // 00: Dữ liệu gốc từ ID/EX
    .in01(WB_data_wire),            // 01: Forward từ MEM/WB (Dữ liệu chốt cuối cùng)
    .in10(EXEMEMALUResult_wire),    // 10: Forward từ EX/MEM (Kết quả ALU lệnh trước)
    .sel(ForwardA_wire),
    .out(alu_input_A)               // Xuất ra dây alu_input_A
);
MUX3to1 Mux_ForwardB(
    .in00(IDEXERd2_wire),           // 00: Dữ liệu gốc từ ID/EX
    .in01(WB_data_wire),            // 01: Forward từ MEM/WB
    .in10(EXEMEMALUResult_wire),    // 10: Forward từ EX/MEM
    .sel(ForwardB_wire),
    .out(forwarded_B_wire)          // Xuất ra dây forwarded_B_wire
);
// Immediate Generator
immediate_generator Imm_Gen(.instruction(if_id_decode_wire),.imm_out(immgen_wire));
// ALU Mux
MUX2to1 Imm_Mux(.input0(forwarded_B_wire),.input1(IDEXEImmGen_wire),.select(IDEXEALUSrc_wire),.out(muxtoAlu));
// Data Memory
Data_Memory Data_Mem(.clk(clk),.rst(rst),.MemRead(EXEMEMMemRead_wire),.MemWrite(EXEMEMMemWrite_wire),.address(EXEMEMALUResult_wire),.write_data(EXEMEMRd2_wire),.read_data(read_data_wire));
// MEM/WB Reg
MEMWB_Reg MEMWB_Reg(
.clk(clk), .rst(rst),         
.MEMRegWrite_in(EXEMEMRegWrite_wire),.MEMMemToReg_in(EXEMEMMemToReg_wire), .MEMRead_data_in(read_data_wire), .MEMAddress_in(EXEMEMALUResult_wire),.MEMRd_in(EXEMEMRd_wire),
.WBRegWrite_out(MEMWB_RegWrite_wire),.WBMemToReg_out(MEMWB_MemtoReg_wire),.WBRead_data_out(MEMWB_ReadData_wire), .WBAddress_out(MEMWB_Address_wire),.WBRd_out(MEMWBRd_wire));

// WB Mux
MUX2to1_DataMemory WB_Mux(.input0(MEMWB_Address_wire),.input1(MEMWB_ReadData_wire),.select(MEMWB_MemtoReg_wire),.out(WB_data_wire));
endmodule
