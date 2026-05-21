`timescale 1ns/10ps

module instruction_decode(
    output logic Reg2Loc,
    output logic [1:0] ALUSrc,
    output logic [1:0] MemtoReg,
    output logic RegWrite,
    output logic MemWrite,
    output logic BrTaken,
    output logic UncondBr,
    output logic [2:0] ALUOp,
    output logic MemRead,
    output logic FlagWrite,
    output logic BrReg,
    output logic [63:0] Da,
    output logic [63:0] Db,
    output logic [63:0] SEAAddr9,
    output logic [63:0] SEAAddr19,
    output logic [63:0] SEAAddr26,
    output logic [63:0] ALUImm,
    input logic [63:0] Dwrite,
    input logic [31:0] Instr,
    input logic clk,
    input logic ALUZero,
    input logic Negative,
    input logic Overflow
    );

    logic [4:0]   Rd, Rm, Rn;
    logic [4:0] Aa, Ab;
    logic [4:0] Aw;
    

    // control unit
    control gen_cntrl_signal(
        .Instr,
        .ALUZero,
        .Negative,
        .Overflow,
        .Reg2Loc,
        .ALUSrc,
        .MemtoReg,
        .RegWrite,
        .MemWrite,
        .BrTaken,
        .UncondBr,
        .ALUOp,
        .MemRead,
        .FlagWrite,
        .BrReg
    );

    // === Operand Fetch ===
   
    operand_fetch op(
        .Instr,
        .Rd,
        .Rm,
        .Rn,
        .SEAAddr9,
        .SEAAddr19,
        .SEAAddr26,
        .ALUImm
    );

    // registers
   
    mux2_1_Nbit #(5) read_reg_2(.out(Ab), .i0(Rd), .i1(Rm), .sel(Reg2Loc));    
    mux2_1_Nbit #(5) write_reg(.out(Aw), .i0(Rd), .i1(5'd30), .sel(BrTaken)); // might need sep signal
    mux2_1_Nbit #(5) read_reg_1(
        .out(Aa),
        .i0(Rn),    // BrReg=0: normal, use Rn
        .i1(Rd),    // BrReg=1: BR instruction, use Rd
        .sel(BrReg)
    );

    regfile register_file(
        .ReadRegister1(Aa),
        .ReadRegister2(Ab),
        .ReadData1(Da),
        .ReadData2(Db),
        .WriteData(Dwrite),
        .WriteRegister(Aw),
        .RegWrite,
        .clk
    );

    
endmodule