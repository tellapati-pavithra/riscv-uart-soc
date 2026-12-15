module soc #(
    parameter PROGRAM      = "sim/hello.hex",
  parameter CLKS_PER_BIT = 4
)(
  input  clk,
  input  reset,
  output uart_tx_pin,
  input  uart_rx_pin
);

  // chef <-> recipe book
  wire [31:0] imem_addr;
  wire [31:0] imem_rdata;

  // chef <-> hallway
  wire [31:0] dmem_addr;
  wire [31:0] dmem_wdata;
  wire [31:0] dmem_rdata;
  wire        dmem_we;
  wire        dmem_en;

  // hallway <-> rooms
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

  cpu u_cpu(
    .clk(clk), .reset(reset),
    .imem_addr(imem_addr), .imem_rdata(imem_rdata),
    .dmem_addr(dmem_addr), .dmem_wdata(dmem_wdata),
    .dmem_we(dmem_we), .dmem_en(dmem_en), .dmem_rdata(dmem_rdata)
  );

  bus u_bus(
    .addr(dmem_addr), .en(dmem_en), .we(dmem_we),
    .wdata(dmem_wdata), .rdata(dmem_rdata),
    .rom_addr(rom_addr), .rom_rdata(rom_rdata),
    .ram_we(ram_we), .ram_addr(ram_addr),
    .ram_wdata(ram_wdata), .ram_rdata(ram_rdata),
    .uart_sel(uart_sel), .uart_we(uart_we), .uart_addr(uart_addr),
    .uart_wdata(uart_wdata), .uart_rdata(uart_rdata)
  );

  rom #(.FILE(PROGRAM)) u_rom(
    .addr(imem_addr[9:2]),  .rdata(imem_rdata),
    .addr2(rom_addr),       .rdata2(rom_rdata)
  );

  ram u_ram(
    .clk(clk), .we(ram_we), .addr(ram_addr),
    .wdata(ram_wdata), .rdata(ram_rdata)
  );

  uart #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_uart(
    .clk(clk), .reset(reset),
    .sel(uart_sel), .we(uart_we), .addr(uart_addr),
    .wdata(uart_wdata), .rdata(uart_rdata),
    .tx(uart_tx_pin), .rx(uart_rx_pin)
  );

endmodule
