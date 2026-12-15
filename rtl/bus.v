module bus(
  input      [31:0] addr,
  input             en,
  input             we,
  input      [31:0] wdata,
  output reg [31:0] rdata,

  output     [7:0]  rom_addr,
  input      [31:0] rom_rdata,

  output            ram_we,
  output     [7:0]  ram_addr,
  output     [31:0] ram_wdata,
  input      [31:0] ram_rdata,

  output            uart_sel,
  output            uart_we,
  output     [1:0]  uart_addr,
  output     [31:0] uart_wdata,
  input      [31:0] uart_rdata
);

  wire in_range = (addr[31:18] == 14'd0);

  wire sel_rom  = in_range & (addr[17:16] == 2'b00);
  wire sel_ram  = in_range & (addr[17:16] == 2'b01);
  wire sel_uart = in_range & (addr[17:16] == 2'b10);

  assign rom_addr = addr[9:2];

  assign ram_addr  = addr[9:2];
  assign ram_wdata = wdata;
  assign ram_we    = en & we & sel_ram;

  assign uart_sel   = en & sel_uart;
  assign uart_we    = we;
  assign uart_addr  = addr[3:2];
  assign uart_wdata = wdata;

  always @(*) begin
    if (sel_rom)
      rdata = rom_rdata;
    else if (sel_ram)
      rdata = ram_rdata;
    else if (sel_uart)
      rdata = uart_rdata;
    else
      rdata = 32'd0;
  end

endmodule