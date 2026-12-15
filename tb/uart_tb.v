`timescale 1ns/1ps

module uart_tb;

  reg         clk;
  reg         reset;
  reg         sel;
  reg         we;
  reg  [1:0]  addr;
  reg  [31:0] wdata;
  wire [31:0] rdata;
  wire        line;

  uart #(.CLKS_PER_BIT(4)) dut(
    .clk(clk), .reset(reset), .sel(sel), .we(we),
    .addr(addr), .wdata(wdata), .rdata(rdata),
    .tx(line), .rx(line)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  task bus_write(input [1:0] a, input [31:0] d);
    begin
      @(negedge clk);
      sel = 1; we = 1; addr = a; wdata = d;
      @(negedge clk);
      sel = 0; we = 0;
    end
  endtask

  task bus_read(input [1:0] a, output [31:0] d);
    begin
      @(negedge clk);
      sel = 1; we = 0; addr = a;
      #1;
      d = rdata;
      @(negedge clk);
      sel = 0;
    end
  endtask

  task send_and_check(input [7:0] b);
    reg [31:0] st;
    integer n;
    begin
      bus_write(2'd0, {24'd0, b});

      bus_read(2'd1, st);
      if (st[0] == 1'b1) $display("PASS: busy light is on after sending");
      else               $display("FAIL: busy light is off");

      n = 0; st = 0;
      while (st[1] == 1'b0 && n < 300) begin
        bus_read(2'd1, st);
        n = n + 1;
      end
      if (st[1] == 1'b1) $display("PASS: arrived light turned on");
      else               $display("FAIL: timeout, no letter arrived");

      bus_read(2'd2, st);
      if (st[7:0] == b) $display("PASS: took out letter %h from the inbox", st[7:0]);
      else              $display("FAIL: sent %h but inbox had %h", b, st[7:0]);

      bus_read(2'd1, st);
      if (st[1] == 1'b0) $display("PASS: arrived light off after taking the letter");
      else               $display("FAIL: arrived light is still on");
    end
  endtask

  initial begin
    $dumpfile("sim/uart.vcd");
    $dumpvars(0, uart_tb);

    reset = 1; sel = 0; we = 0; addr = 2'd0; wdata = 32'd0;
    repeat (3) @(posedge clk);
    reset = 0;

    begin : first_check
      reg [31:0] st;
      bus_read(2'd1, st);
      if (st == 32'd0) $display("PASS: both lights off at the start");
      else             $display("FAIL: status at start was %h", st);
    end

    send_and_check(8'h48);
    send_and_check(8'h69);

    $finish;
  end

endmodule
