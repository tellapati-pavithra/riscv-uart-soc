`timescale 1ns/1ps

module rom_tb;

  reg  [7:0]  addr;
  wire [31:0] rdata;

  rom #(.FILE("sim/rom_test.hex")) dut(.addr(addr), .rdata(rdata));

  initial begin
    addr = 8'd0; #1;
    if (rdata == 32'h00000013) $display("PASS: page 0 is 00000013");
    else $display("FAIL: page 0 is %h", rdata);

    addr = 8'd1; #1;
    if (rdata == 32'hDEADBEEF) $display("PASS: page 1 is DEADBEEF");
    else $display("FAIL: page 1 is %h", rdata);

    addr = 8'd2; #1;
    if (rdata == 32'h12345678) $display("PASS: page 2 is 12345678");
    else $display("FAIL: page 2 is %h", rdata);

    $finish;
  end

endmodule