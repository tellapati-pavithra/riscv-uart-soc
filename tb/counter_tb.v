`timescale 1ns/1ps

module counter_tb;

  reg clk;
  reg reset;
  wire [3:0] count;

  counter dut(.clk(clk), .reset(reset), .count(count));

  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    $dumpfile("sim/counter.vcd");
    $dumpvars(0, counter_tb);

    reset = 1;
    #12;
    reset = 0;

    repeat (5) @(posedge clk);
    #1;
    if (count == 4'd5)
      $display("PASS: counted to 5");
    else
      $display("FAIL: expected 5 but got %d", count);

    reset = 1;
    @(posedge clk);
    #1;
    if (count == 4'd0)
      $display("PASS: reset sent it back to 0");
    else
      $display("FAIL: expected 0 but got %d", count);

    $finish;
  end

endmodule