module uart #(
  parameter CLKS_PER_BIT = 4
)(
  input         clk,
  input         reset,
  input         sel,
  input         we,
  input  [1:0]  addr,
  input  [31:0] wdata,
  output reg [31:0] rdata,
  output        tx,
  input         rx
);

  wire        busy;
  wire [7:0]  rx_byte;
  wire        rx_valid;

  reg [7:0]   rx_reg;
  reg         rx_full;

  wire tx_start = sel & we & (addr == 2'd0) & ~busy;
  wire rx_take  = sel & ~we & (addr == 2'd2);

  uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_tx(
    .clk(clk), .reset(reset), .start(tx_start),
    .data(wdata[7:0]), .tx(tx), .busy(busy)
  );

  uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_rx(
    .clk(clk), .reset(reset), .rx(rx),
    .data(rx_byte), .valid(rx_valid)
  );

  always @(posedge clk) begin
    if (reset) begin
      rx_reg  <= 8'd0;
      rx_full <= 1'b0;
    end else begin
      if (rx_take)
        rx_full <= 1'b0;
      if (rx_valid) begin
        rx_reg  <= rx_byte;
        rx_full <= 1'b1;
      end
    end
  end

  always @(*) begin
    case (addr)
      2'd1:    rdata = {30'd0, rx_full, busy};
      2'd2:    rdata = {24'd0, rx_reg};
      default: rdata = 32'd0;
    endcase
  end

endmodule