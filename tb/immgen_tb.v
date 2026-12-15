`timescale 1ns/1ps

module immgen_tb;

  reg  [31:0] instr;
  wire [31:0] imm;

  integer fails;

  immgen dut(.instr(instr), .imm(imm));

  task check(input [8*20-1:0] name, input [31:0] i, input [31:0] expected);
    begin
      instr = i;
      #1;
      if (imm === expected) $display("PASS: %0s gives %h", name, imm);
      else begin
        $display("FAIL: %0s expected %h but got %h", name, expected, imm);
        fails = fails + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("sim/immgen.vcd");
    $dumpvars(0, immgen_tb);
    fails = 0;

    check("addi x1,x0,5",    32'h00500093, 32'h00000005);
    check("addi x1,x0,-1",   32'hFFF00093, 32'hFFFFFFFF);
    check("sw x2,8(x1)",     32'h0020A423, 32'h00000008);
    check("sw x2,-4(x1)",    32'hFE20AE23, 32'hFFFFFFFC);
    check("beq x1,x2,8",     32'h00208463, 32'h00000008);
    check("beq x1,x2,-8",    32'hFE208CE3, 32'hFFFFFFF8);
    check("lui x1,0x12345",  32'h123450B7, 32'h12345000);
    check("auipc x1,0xFFFFF",32'hFFFFF097, 32'hFFFFF000);
    check("jal x1,8",        32'h008000EF, 32'h00000008);
    check("jal x0,-4",       32'hFFDFF06F, 32'hFFFFFFFC);

    if (fails == 0) $display("ALL IMMEDIATE TESTS PASSED");
    else            $display("%0d IMMEDIATE TESTS FAILED", fails);

    $finish;
  end

endmodule
