`timescale 1ns/1ps

module regfile_tb;

  reg         clk;
  reg         we;
  reg  [4:0]  waddr;
  reg  [31:0] wdata;
  reg  [4:0]  raddr1;
  reg  [4:0]  raddr2;
  wire [31:0] rdata1;
  wire [31:0] rdata2;

  integer fails;

  regfile dut(
    .clk(clk), .we(we), .waddr(waddr), .wdata(wdata),
    .raddr1(raddr1), .rdata1(rdata1),
    .raddr2(raddr2), .rdata2(rdata2)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  task write_reg(input [4:0] r, input [31:0] d);
    begin
      @(negedge clk);
      we = 1; waddr = r; wdata = d;
      @(negedge clk);
      we = 0;
    end
  endtask

  initial begin
    $dumpfile("sim/regfile.vcd");
    $dumpvars(0, regfile_tb);
    fails = 0;

    we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;

    write_reg(5'd5, 32'h00001234);
    write_reg(5'd6, 32'h0000ABCD);

    raddr1 = 5'd5; raddr2 = 5'd6; #1;
    if (rdata1 == 32'h00001234 && rdata2 == 32'h0000ABCD)
      $display("PASS: two registers read at the same time");
    else begin
      $display("FAIL: read %h and %h", rdata1, rdata2);
      fails = fails + 1;
    end

    raddr1 = 5'd6; raddr2 = 5'd6; #1;
    if (rdata1 == 32'h0000ABCD && rdata2 == 32'h0000ABCD)
      $display("PASS: both ports can read the same register");
    else begin
      $display("FAIL: same-register read gave %h and %h", rdata1, rdata2);
      fails = fails + 1;
    end

    write_reg(5'd0, 32'hFFFFFFFF);
    raddr1 = 5'd0; #1;
    if (rdata1 == 32'd0) $display("PASS: x0 stays 0 even after a write");
    else begin
      $display("FAIL: x0 became %h", rdata1);
      fails = fails + 1;
    end

    @(negedge clk);
    we = 0; waddr = 5'd5; wdata = 32'hDEADBEEF;
    @(negedge clk);
    raddr1 = 5'd5; #1;
    if (rdata1 == 32'h00001234) $display("PASS: write with we=0 was ignored");
    else begin
      $display("FAIL: x5 changed to %h", rdata1);
      fails = fails + 1;
    end

    write_reg(5'd31, 32'h31313131);
    raddr1 = 5'd31; #1;
    if (rdata1 == 32'h31313131) $display("PASS: last register x31 works");
    else begin
      $display("FAIL: x31 holds %h", rdata1);
      fails = fails + 1;
    end

    if (fails == 0) $display("ALL REGISTER FILE TESTS PASSED");
    else            $display("%0d REGISTER FILE TESTS FAILED", fails);

    $finish;
  end

endmodule