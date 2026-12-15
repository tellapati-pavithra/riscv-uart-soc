`timescale 1ns/1ps

module bus_tb;

  reg         clk;
  reg         reset;
  reg  [31:0] addr;
  reg         en;
  reg         we;
  reg  [31:0] wdata;
  wire [31:0] rdata;

  wire [7:0]  rom_addr;
  wire [31:0] rom_rdata;
  wire        ram_we;
  wire [7:0]  ram_addr;
  wire [31:0] ram_wdata;
  wire [31:0] ram_rdata;
  wire        uart_sel;
  wire        uart_we;
  wire [1:0]  uart_addr;
  wire [31:0] uart_wdata;
  wire [31:0] uart_rdata;
  wire        line;

  reg [31:0] got;
  integer    n;

  bus dut(
    .addr(addr), .en(en), .we(we), .wdata(wdata), .rdata(rdata),
    .rom_addr(rom_addr), .rom_rdata(rom_rdata),
    .ram_we(ram_we), .ram_addr(ram_addr),
    .ram_wdata(ram_wdata), .ram_rdata(ram_rdata),
    .uart_sel(uart_sel), .uart_we(uart_we), .uart_addr(uart_addr),
    .uart_wdata(uart_wdata), .uart_rdata(uart_rdata)
  );

  rom #(.FILE("sim/rom_test.hex")) u_rom(
    .addr(rom_addr), .rdata(rom_rdata)
  );

  ram u_ram(
    .clk(clk), .we(ram_we), .addr(ram_addr),
    .wdata(ram_wdata), .rdata(ram_rdata)
  );

  uart #(.CLKS_PER_BIT(4)) u_uart(
    .clk(clk), .reset(reset), .sel(uart_sel), .we(uart_we),
    .addr(uart_addr), .wdata(uart_wdata), .rdata(uart_rdata),
    .tx(line), .rx(line)
  );

  initial clk = 0;
  always #5 clk = ~clk;

  task bus_write(input [31:0] a, input [31:0] d);
    begin
      @(negedge clk);
      en = 1; we = 1; addr = a; wdata = d;
      @(negedge clk);
      en = 0; we = 0;
    end
  endtask

  task bus_read(input [31:0] a);
    begin
      @(negedge clk);
      en = 1; we = 0; addr = a;
      #1;
      got = rdata;
      @(negedge clk);
      en = 0;
    end
  endtask

  initial begin
    #200000;
    $display("FAIL: timeout");
    $finish;
  end

  initial begin
    $dumpfile("sim/bus.vcd");
    $dumpvars(0, bus_tb);

    reset = 1; en = 0; we = 0; addr = 32'd0; wdata = 32'd0; got = 32'd0;
    repeat (3) @(posedge clk);
    reset = 0;

    // ---- ROM doors ----
    bus_read(32'h00000000);
    if (got == 32'h00000013) $display("PASS: ROM word 0 (address 00000000) is 00000013");
    else                     $display("FAIL: ROM word 0 is %h", got);

    bus_read(32'h00000004);
    if (got == 32'hDEADBEEF) $display("PASS: ROM word 1 (address 00000004) is DEADBEEF");
    else                     $display("FAIL: ROM word 1 is %h", got);

    // ---- RAM doors ----
    bus_write(32'h00010000, 32'hCAFEF00D);
    bus_read (32'h00010000);
    if (got == 32'hCAFEF00D) $display("PASS: wrote and read back RAM box 0 (CAFEF00D)");
    else                     $display("FAIL: RAM box 0 holds %h", got);

    bus_write(32'h00010004, 32'h11111111);
    bus_read (32'h00010004);
    if (got == 32'h11111111) $display("PASS: RAM box 1 is separate (11111111)");
    else                     $display("FAIL: RAM box 1 holds %h", got);

    bus_read(32'h00010000);
    if (got == 32'hCAFEF00D) $display("PASS: RAM box 0 still CAFEF00D");
    else                     $display("FAIL: RAM box 0 changed to %h", got);

    bus_read(32'h00000000);
    if (got == 32'h00000013) $display("PASS: ROM word 0 untouched by RAM write");
    else                     $display("FAIL: ROM word 0 changed to %h", got);

    // ---- write with en = 0 must do nothing ----
    @(negedge clk);
    en = 0; we = 1; addr = 32'h00010004; wdata = 32'hBADBAD00;
    @(negedge clk);
    we = 0;
    bus_read(32'h00010004);
    if (got == 32'h11111111) $display("PASS: write with en=0 was ignored");
    else                     $display("FAIL: RAM box 1 changed to %h", got);

    // ---- unmapped doors ----
    bus_read(32'h00030000);
    if (got == 32'd0) $display("PASS: unmapped address 00030000 reads 0");
    else              $display("FAIL: address 00030000 read %h", got);

    bus_read(32'h80000000);
    if (got == 32'd0) $display("PASS: unmapped address 80000000 reads 0");
    else              $display("FAIL: address 80000000 read %h", got);

    bus_write(32'h00030000, 32'hBADBAD00);
    bus_write(32'h80010000, 32'hBADBAD00);
    bus_read (32'h00010000);
    if (got == 32'hCAFEF00D) $display("PASS: writes to wrong doors did not disturb RAM");
    else                     $display("FAIL: RAM box 0 changed to %h", got);

    // ---- UART through the hallway ----
    bus_write(32'h00020000, 32'h0000004B);
    n = 0; got = 32'd0;
    while (got[1] == 1'b0 && n < 300) begin
      bus_read(32'h00020004);
      n = n + 1;
    end
    bus_read(32'h00020008);
    if (got[7:0] == 8'h4B) $display("PASS: UART letter 4B came back through the hallway");
    else                   $display("FAIL: UART inbox held %h", got[7:0]);

    $finish;
  end

endmodule