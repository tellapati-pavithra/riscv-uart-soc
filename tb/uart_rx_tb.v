`timescale 1ns/1ps

module uart_rx_tb;

  reg        clk;
  reg        reset;
  reg        start;
  reg  [7:0] tx_data;
  wire       line;
  wire       busy;
  wire [7:0] rx_data;
  wire       valid;

  integer valid_count;

  uart_tx #(.CLKS_PER_BIT(4)) sender(
    .clk(clk), .reset(reset), .start(start),
    .data(tx_data), .tx(line), .busy(busy)
  );

  uart_rx #(.CLKS_PER_BIT(4)) receiver(
    .clk(clk), .reset(reset), .rx(line),
    .data(rx_data), .valid(valid)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  initial valid_count = 0;
  always @(posedge clk) begin
    if (valid) valid_count = valid_count + 1;
  end

  task send_and_check(input [7:0] b);
    begin
      @(negedge clk);
      tx_data = b;
      start   = 1;
      @(negedge clk);
      start   = 0;

      @(posedge valid);
      #1;
      if (rx_data == b) $display("PASS: sent %h, received %h", b, rx_data);
      else              $display("FAIL: sent %h but received %h", b, rx_data);

      wait (busy == 0);
    end
  endtask

  initial begin
    #200000;
    $display("FAIL: timeout, no letter ever arrived");
    $finish;
  end

  initial begin
    $dumpfile("sim/uart_rx.vcd");
    $dumpvars(0, uart_rx_tb);

    reset = 1; start = 0; tx_data = 8'd0;
    repeat (3) @(posedge clk);
    reset = 0;

    send_and_check(8'h41);
    send_and_check(8'h55);
    send_and_check(8'h00);
    send_and_check(8'hFF);

    #20;
    if (valid_count == 4) $display("PASS: exactly 4 letters received");
    else                  $display("FAIL: expected 4 letters but got %0d", valid_count);

    $finish;
  end

endmodule