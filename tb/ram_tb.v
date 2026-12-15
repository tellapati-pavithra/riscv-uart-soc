`timescale 1ns/1ps

module ram_tb;

  reg         clk;
  reg         we;
  reg  [7:0]  addr;
  reg  [31:0] wdata;
  wire [31:0] rdata;

  ram dut(.clk(clk), .we(we), .addr(addr), .wdata(wdata), .rdata(rdata));

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    $dumpfile("sim/ram.vcd");
    $dumpvars(0, ram_tb);

    we = 0; addr = 8'd0; wdata = 32'd0;

    // put DEADBEEF in box 3
    @(negedge clk);
    we = 1; addr = 8'd3; wdata = 32'hDEADBEEF;

    // put 12345678 in box 7
    @(negedge clk);
    addr = 8'd7; wdata = 32'h12345678;

    // stop writing, then look at the boxes
    @(negedge clk);
    we = 0;

    addr = 8'd3; #1;
    if (rdata == 32'hDEADBEEF) $display("PASS: box 3 holds DEADBEEF");
    else $display("FAIL: box 3 holds %h", rdata);

    addr = 8'd7; #1;
    if (rdata == 32'h12345678) $display("PASS: box 7 holds 12345678");
    else $display("FAIL: box 7 holds %h", rdata);

    // try to sneak a write in WITHOUT permission
    addr = 8'd3; wdata = 32'hFFFFFFFF;
    @(negedge clk);
    #1;
    if (rdata == 32'hDEADBEEF) $display("PASS: no permission, box 3 unchanged");
    else $display("FAIL: box 3 changed to %h", rdata);

    // now write WITH permission
    we = 1;
    @(negedge clk);
    we = 0;
    #1;
    if (rdata == 32'hFFFFFFFF) $display("PASS: with permission, box 3 updated");
    else $display("FAIL: box 3 holds %h", rdata);

    $finish;
  end

endmodule