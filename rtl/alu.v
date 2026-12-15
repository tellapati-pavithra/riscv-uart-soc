module alu(
  input      [31:0] a,
  input      [31:0] b,
  input      [3:0]  op,
  output reg [31:0] result,
  output            eq,
  output            lt,
  output            ltu
);

  localparam OP_ADD  = 4'd0;
  localparam OP_SUB  = 4'd1;
  localparam OP_AND  = 4'd2;
  localparam OP_OR   = 4'd3;
  localparam OP_XOR  = 4'd4;
  localparam OP_SLL  = 4'd5;
  localparam OP_SRL  = 4'd6;
  localparam OP_SRA  = 4'd7;
  localparam OP_SLT  = 4'd8;
  localparam OP_SLTU = 4'd9;

  assign eq  = (a == b);
  assign lt  = ($signed(a) < $signed(b));
  assign ltu = (a < b);

  always @(*) begin
    case (op)
      OP_ADD:  result = a + b;
      OP_SUB:  result = a - b;
      OP_AND:  result = a & b;
      OP_OR:   result = a | b;
      OP_XOR:  result = a ^ b;
      OP_SLL:  result = a << b[4:0];
      OP_SRL:  result = a >> b[4:0];
      OP_SRA:  result = $signed(a) >>> b[4:0];
      OP_SLT:  result = {31'd0, lt};
      OP_SLTU: result = {31'd0, ltu};
      default: result = 32'd0;
    endcase
  end

endmodule
