`timescale 1ns/1ps

module cpu_tb;

  reg         clk;
  reg         reset;

  wire [31:0] imem_addr;
  wire [31:0] imem_rdata;
  wire [31:0] dmem_addr;
  wire [31:0] dmem_wdata;
  wire        dmem_we;
  wire        dmem_en;
  wire [31:0] dmem_rdata;

  reg [31:0] imem [0:255];
  reg [31:0] dmem [0:255];

  integer i;
  integer fails;

  cpu dut(
    .clk(clk), .reset(reset),
    .imem_addr(imem_addr), .imem_rdata(imem_rdata),
    .dmem_addr(dmem_addr), .dmem_wdata(dmem_wdata),
    .dmem_we(dmem_we), .dmem_en(dmem_en), .dmem_rdata(dmem_rdata)
  );

  assign imem_rdata = imem[imem_addr[9:2]];
  assign dmem_rdata = dmem[dmem_addr[9:2]];

  always @(posedge clk) begin
    if (dmem_en && dmem_we)
      dmem[dmem_addr[9:2]] <= dmem_wdata;
  end

  initial clk = 0;
  always #5 clk = ~clk;

  task check_reg(input [8*28-1:0] name, input [4:0] r, input [31:0] expected);
    begin
      if (dut.u_rf.regs[r] === expected) $display("PASS: x%0d %0s", r, name);
      else begin
        $display("FAIL: x%0d %0s expected %h but holds %h", r, name, expected, dut.u_rf.regs[r]);
        fails = fails + 1;
      end
    end
  endtask

  task check_mem(input [8*28-1:0] name, input integer idx, input [31:0] expected);
    begin
      if (dmem[idx] === expected) $display("PASS: shelf box %0d %0s", idx, name);
      else begin
        $display("FAIL: shelf box %0d %0s expected %h but holds %h", idx, name, expected, dmem[idx]);
        fails = fails + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("sim/cpu.vcd");
    $dumpvars(0, cpu_tb);
    fails = 0;

    for (i = 0; i < 256; i = i + 1) begin
      imem[i] = 32'd0;
      dmem[i] = 32'd0;
    end
    $readmemh("sim/prog1.hex", imem);

    reset = 1;
    repeat (3) @(posedge clk);
    @(negedge clk);
    reset = 0;

    repeat (300) @(posedge clk);
    #1;

    check_reg("add result",               5'd3,  32'd12);
    check_reg("sub result",               5'd4,  32'd2);
    check_reg("and result",               5'd5,  32'd4);
    check_reg("or result",                5'd6,  32'd15);
    check_reg("xor result",               5'd7,  32'd11);
    check_reg("shift left",               5'd8,  32'd80);
    check_reg("negative number",          5'd9,  32'hFFFFFFF0);
    check_reg("shift right keeping sign", 5'd10, 32'hFFFFFFFC);
    check_reg("shift right plain",        5'd11, 32'd15);
    check_reg("signed compare",           5'd12, 32'd1);
    check_reg("unsigned compare",         5'd13, 32'd0);
    check_reg("lui",                      5'd14, 32'h12345000);
    check_reg("auipc",                    5'd15, 32'd56);
    check_reg("lw box 0",                 5'd16, 32'd12);
    check_reg("lw box 1",                 5'd17, 32'h12345000);
    check_reg("add after loads",          5'd18, 32'h1234500C);
    check_reg("loop sum 1..5",            5'd20, 32'd15);
    check_reg("branch score",             5'd21, 32'd7);
    check_reg("call and return",          5'd22, 32'd111);
    check_reg("return address",           5'd1,  32'd164);

    check_mem("holds 12",                 0, 32'd12);
    check_mem("holds 12345000",           1, 32'h12345000);
    check_mem("holds loop sum 15",        2, 32'd15);

    if (dut.u_rf.regs[0] === 32'd0) $display("PASS: x0 is still 0");
    else begin $display("FAIL: x0 is %h", dut.u_rf.regs[0]); fails = fails + 1; end

    if (dut.pc === 32'd168) $display("PASS: chef is waiting in the end loop (pc = 168)");
    else begin $display("FAIL: pc is %0d instead of 168", dut.pc); fails = fails + 1; end

    if (fails == 0) $display("ALL CPU TESTS PASSED");
    else            $display("%0d CPU TESTS FAILED", fails);

    $finish;
  end

endmodule