`timescale 1ns/1ps

module alu_tb;

  reg  [31:0] a;
  reg  [31:0] b;
  reg  [3:0]  op;
  wire [31:0] result;
  wire        eq, lt, ltu;

  integer fails;

  alu dut(.a(a), .b(b), .op(op), .result(result), .eq(eq), .lt(lt), .ltu(ltu));

  task check(input [8*8-1:0] name, input [3:0] o, input [31:0] x, input [31:0] y, input [31:0] expected);
    begin
      op = o; a = x; b = y;
      #1;
      if (result === expected) $display("PASS: %0s", name);
      else begin
        $display("FAIL: %0s expected %h but got %h", name, expected, result);
        fails = fails + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("sim/alu.vcd");
    $dumpvars(0, alu_tb);
    fails = 0;

    check("ADD",       4'd0, 32'd7,         32'd5,         32'd12);
    check("ADD wrap",  4'd0, 32'hFFFFFFFF,  32'd1,         32'd0);
    check("SUB",       4'd1, 32'd7,         32'd5,         32'd2);
    check("SUB neg",   4'd1, 32'd5,         32'd7,         32'hFFFFFFFE);
    check("AND",       4'd2, 32'hF0F0F0F0,  32'hFF00FF00,  32'hF000F000);
    check("OR",        4'd3, 32'hF0F0F0F0,  32'h0F0F0F0F,  32'hFFFFFFFF);
    check("XOR",       4'd4, 32'hFFFF0000,  32'hFF00FF00,  32'h00FFFF00);
    check("SLL",       4'd5, 32'd1,         32'd4,         32'd16);
    check("SRL",       4'd6, 32'h80000000,  32'd4,         32'h08000000);
    check("SRA",       4'd7, 32'h80000000,  32'd4,         32'hF8000000);
    check("SLT yes",   4'd8, 32'hFFFFFFFF,  32'd1,         32'd1);
    check("SLT no",    4'd8, 32'd1,         32'hFFFFFFFF,  32'd0);
    check("SLTU yes",  4'd9, 32'd1,         32'hFFFFFFFF,  32'd1);
    check("SLTU no",   4'd9, 32'hFFFFFFFF,  32'd1,         32'd0);

    a = 32'd9; b = 32'd9; op = 4'd0; #1;
    if (eq == 1'b1) $display("PASS: eq flag on equal numbers");
    else begin $display("FAIL: eq flag"); fails = fails + 1; end

    a = 32'hFFFFFFFF; b = 32'd1; #1;
    if (lt == 1'b1 && ltu == 1'b0) $display("PASS: lt and ltu flags differ for -1 vs 1");
    else begin $display("FAIL: lt/ltu flags"); fails = fails + 1; end

    if (fails == 0) $display("ALL ALU TESTS PASSED");
    else            $display("%0d ALU TESTS FAILED", fails);

    $finish;
  end

endmodule