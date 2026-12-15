module ram(
  input         clk,
  input         we,
  input  [7:0]  addr,
  input  [31:0] wdata,
  output [31:0] rdata
);

  reg [31:0] mem [0:255];

  always @(posedge clk) begin
    if (we)
      mem[addr] <= wdata;
  end

  assign rdata = mem[addr];

endmodule