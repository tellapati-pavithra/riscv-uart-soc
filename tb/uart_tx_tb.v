`timescale 1ns/1ps

module uart_tx_tb;

  reg        clk;
  reg        reset;
  reg        start;
  reg  [7:0] data;
  wire       tx;
  wire       busy;

  uart_tx #(.CLKS_PER_BIT(4)) dut(
    .clk(clk), .reset(reset), .start(start),
    .data(data), .tx(tx), .busy(busy)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  task send_and_check(input [7:0] b);
    integer i;
    reg [7:0] got;
    begin
      @(negedge clk);
      data  = b;
      start = 1;
      @(negedge tx);
      start = 0;

      #20;
      if (tx == 1'b0) $display("PASS: start bit is 0");
      else            $display("FAIL: start bit was %b", tx);

      for (i = 0; i < 8; i = i + 1) begin
        #40;
        got[i] = tx;
      end
      if (got == b) $display("PASS: received %h", got);
      else          $display("FAIL: sent %h but received %h", b, got);

      #40;
      if (tx == 1'b1) $display("PASS: stop bit is 1");
      else            $display("FAIL: stop bit was %b", tx);

      #30;
      if (busy == 1'b0) $display("PASS: busy went low");
      else              $display("FAIL: busy is still high");
    end
  endtask

  initial begin
    #100000;
    $display("FAIL: timeout, the wire never moved");
    $finish;
  end

  initial begin
    $dumpfile("sim/uart_tx.vcd");
    $dumpvars(0, uart_tx_tb);

    reset = 1; start = 0; data = 8'd0;
    repeat (3) @(posedge clk);
    reset = 0;

    send_and_check(8'h41);
    send_and_check(8'h55);

    $finish;
  end

endmodule