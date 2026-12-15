`timescale 1ns/1ps

module hello_tb;

  reg         clk;
  reg         reset;
  wire        line;
  wire [7:0]  term_data;
  wire        term_valid;

  reg [8*25-1:0] shift;
  integer        count;

  soc #(.PROGRAM("sim/hello.hex"), .CLKS_PER_BIT(4)) dut(
    .clk(clk), .reset(reset),
    .uart_tx_pin(line), .uart_rx_pin(1'b1)
  );

  uart_rx #(.CLKS_PER_BIT(4)) terminal(
    .clk(clk), .reset(reset), .rx(line),
    .data(term_data), .valid(term_valid)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  always @(posedge clk) begin
    if (term_valid) begin
      $write("%c", term_data);
      shift = {shift[8*24-1:0], term_data};
      count = count + 1;
    end
  end

  initial begin
    #2000000;
    $display("FAIL: timeout, only %0d letters arrived", count);
    $finish;
  end

  initial begin
    $dumpfile("sim/hello.vcd");
    $dumpvars(0, hello_tb);

    shift = 0;
    count = 0;

    reset = 1;
    repeat (3) @(posedge clk);
    @(negedge clk);
    reset = 0;

    $display("---- screen output starts ----");
    wait (count == 25);
    repeat (100) @(posedge clk);
    $display("---- screen output ends ----");

    if (count == 25) $display("PASS: exactly 25 letters were printed");
    else             $display("FAIL: expected 25 letters but got %0d", count);

    if (shift === "Hello from my first SoC!\n") $display("PASS: the message is exactly right");
    else                                        $display("FAIL: the message was wrong");

    if (dut.u_cpu.pc === 32'd40) $display("PASS: chef finished and is waiting in the end loop (pc = 40)");
    else                         $display("FAIL: pc is %0d instead of 40", dut.u_cpu.pc);

    $finish;
  end

endmodule