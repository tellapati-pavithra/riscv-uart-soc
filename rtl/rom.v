module rom #(
  parameter FILE = "sim/rom_test.hex"
)(
  input  [7:0]  addr,
  output [31:0] rdata,
  input  [7:0]  addr2,
  output [31:0] rdata2
);

  reg [31:0] mem [0:255];

  initial begin
    $readmemh(FILE, mem);
  end

  assign rdata  = mem[addr];
  assign rdata2 = mem[addr2];

endmodule