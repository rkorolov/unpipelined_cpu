`timescale 1ns/10ps

module execute(
    output logic [63:0] result,
    output logic Negative,
    output logic ALUZero,
    output logic Zero,
    output logic Overflow,
    output logic Carry_out,
    output logic [63:0] selectedBranchPC,
    input logic Reg2Loc,
    input logic UncondBr,
    input logic [2:0] ALUOp,
    input logic [1:0] ALUSrc,
    input logic [63:0] Da,
    input logic [63:0] Db,
    input logic [63:0] SEAAddr9,
    input logic [63:0] SEAAddr19,
    input logic [63:0] SEAAddr26,
    input logic [63:0] ALUImm,
    input logic clk,
    input logic FlagWrite,
    input logic [63:0] PC,
    input logic BrReg
    );
    
    
    logic [63:0] B;
    
    // chose second ALU operand (either SEAAddr9, ALUImm, or Db)
    mux4_1_Nbit #(64) alu_source(
        .out(B), 
        .in({64'b0, SEAAddr9, ALUImm, Db}), 
        .sel(ALUSrc)
    );

    // flags
    logic negative, zero, overflow, carry_out;
    alu a(
        .A(Da),
        .B,
        .cntrl(ALUOp),
        .result,
        .negative,
        .zero,
        .overflow,
        .carry_out
    );
    assign ALUZero = zero;

    logic [63:0] branchAddr;
    mux2_1_Nbit #(64) branch_mux(
        .out(branchAddr),
        .i1(SEAAddr26),
        .i0(SEAAddr19),
        .sel(UncondBr)
    );

    logic [63:0] shiftedBranchAddr;
    shifter shifted_addr(
        .value(branchAddr),
        .direction(1'b0),
        .distance(6'd2),
        .result(shiftedBranchAddr)
    );

    logic [63:0] branchPC;
    alu branch(
        .A(PC),
        .B(shiftedBranchAddr),
        .cntrl(3'b010),
        .result(branchPC),
        .negative(),
        .zero(),
        .overflow(),
        .carry_out()
    );

    // Select between branchPC and Da (for BR case) to determine next PC
    mux2_1_Nbit #(64) branch_select(
        .out(selectedBranchPC),
        .i1(Da),
        .i0(branchPC),
        .sel(BrReg)
    );

    // generate register flags

    flag_register flags(
        .regFlags({Negative, Zero, Overflow, Carry_out}),
        .aluFlags({
            negative,
            zero,
            overflow,
            carry_out
        }),
        .FlagWrite,
        .clk
    );

endmodule