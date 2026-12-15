`timescale 1ns/1ps

module soc_tb;

  reg  clk;
  reg  reset;
  wire line;

  integer fails;

  soc #(.PROGRAM("sim/prog2.hex"), .CLKS_PER_BIT(4)) dut(
    .clk(clk), .reset(reset),
    .uart_tx_pin(line), .uart_rx_pin(line)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  task check_reg(input [8*28-1:0] name, input [4:0] r, input [31:0] expected);
    begin
      if (dut.u_cpu.u_rf.regs[r] === expected) $display("PASS: x%0d %0s", r, name);
      else begin
        $display("FAIL: x%0d %0s expected %h but holds %h", r, name, expected, dut.u_cpu.u_rf.regs[r]);
        fails = fails + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("sim/soc.vcd");
    $dumpvars(0, soc_tb);
    fails = 0;

    reset = 1;
    repeat (3) @(posedge clk);
    @(negedge clk);
    reset = 0;

    repeat (400) @(posedge clk);
    #1;

    check_reg("shelf write then read",     5'd3,  32'd86);
    check_reg("read the recipe book",      5'd4,  dut.u_rom.mem[0]);
    check_reg("UART idle status",          5'd6,  32'd0);
    check_reg("UART busy after sending",   5'd8,  32'd1);
    check_reg("letter A came back",        5'd10, 32'd65);
    check_reg("status after taking it",    5'd11, 32'd0);

    if (dut.u_ram.mem[0] === 32'd85) $display("PASS: shelf box 0 holds 55 hex");
    else begin $display("FAIL: shelf box 0 holds %h", dut.u_ram.mem[0]); fails = fails + 1; end

    if (dut.u_ram.mem[1] === 32'd86) $display("PASS: shelf box 1 holds 56 hex");
    else begin $display("FAIL: shelf box 1 holds %h", dut.u_ram.mem[1]); fails = fails + 1; end

    if (dut.u_cpu.pc === 32'd68) $display("PASS: chef is waiting in the end loop (pc = 68)");
    else begin $display("FAIL: pc is %0d instead of 68", dut.u_cpu.pc); fails = fails + 1; end

    if (fails == 0) $display("ALL SOC TESTS PASSED");
    else            $display("%0d SOC TESTS FAILED", fails);

    $finish;
  end

endmodule