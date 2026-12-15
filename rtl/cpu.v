module cpu(
  input         clk,
  input         reset,

  output [31:0] imem_addr,
  input  [31:0] imem_rdata,

  output [31:0] dmem_addr,
  output [31:0] dmem_wdata,
  output        dmem_we,
  output        dmem_en,
  input  [31:0] dmem_rdata
);

  localparam OPC_LUI    = 7'b0110111;
  localparam OPC_AUIPC  = 7'b0010111;
  localparam OPC_JAL    = 7'b1101111;
  localparam OPC_JALR   = 7'b1100111;
  localparam OPC_BRANCH = 7'b1100011;
  localparam OPC_LOAD   = 7'b0000011;
  localparam OPC_STORE  = 7'b0100011;
  localparam OPC_OPIMM  = 7'b0010011;
  localparam OPC_OP     = 7'b0110011;

  // ---------- the bookmark ----------
  reg  [31:0] pc;
  assign imem_addr = pc;

  // ---------- read the recipe card ----------
  wire [31:0] instr  = imem_rdata;
  wire [6:0]  opcode = instr[6:0];
  wire [4:0]  rd     = instr[11:7];
  wire [2:0]  funct3 = instr[14:12];
  wire [4:0]  rs1    = instr[19:15];
  wire [4:0]  rs2    = instr[24:20];
  wire        bit30  = instr[30];

  wire is_lui    = (opcode == OPC_LUI);
  wire is_auipc  = (opcode == OPC_AUIPC);
  wire is_jal    = (opcode == OPC_JAL);
  wire is_jalr   = (opcode == OPC_JALR);
  wire is_branch = (opcode == OPC_BRANCH);
  wire is_load   = (opcode == OPC_LOAD);
  wire is_store  = (opcode == OPC_STORE);
  wire is_opimm  = (opcode == OPC_OPIMM);
  wire is_op     = (opcode == OPC_OP);

  wire [31:0] imm;
  immgen u_imm(.instr(instr), .imm(imm));

  // ---------- pockets ----------
  wire [31:0] rs1_data;
  wire [31:0] rs2_data;
  reg  [31:0] wb_data;
  wire        reg_we = ~reset & (is_lui | is_auipc | is_jal | is_jalr |
                                 is_load | is_opimm | is_op);

  regfile u_rf(
    .clk(clk), .we(reg_we), .waddr(rd), .wdata(wb_data),
    .raddr1(rs1), .rdata1(rs1_data),
    .raddr2(rs2), .rdata2(rs2_data)
  );

  // ---------- calculator ----------
  reg  [3:0]  alu_op;
  wire [31:0] alu_b = (is_op | is_branch) ? rs2_data : imm;
  wire [31:0] alu_result;
  wire        alu_eq, alu_lt, alu_ltu;

  always @(*) begin
    alu_op = 4'd0;
    if (is_op | is_opimm) begin
      case (funct3)
        3'b000: alu_op = (is_op & bit30) ? 4'd1 : 4'd0;
        3'b001: alu_op = 4'd5;
        3'b010: alu_op = 4'd8;
        3'b011: alu_op = 4'd9;
        3'b100: alu_op = 4'd4;
        3'b101: alu_op = bit30 ? 4'd7 : 4'd6;
        3'b110: alu_op = 4'd3;
        3'b111: alu_op = 4'd2;
      endcase
    end
  end

  alu u_alu(
    .a(rs1_data), .b(alu_b), .op(alu_op),
    .result(alu_result), .eq(alu_eq), .lt(alu_lt), .ltu(alu_ltu)
  );

  // ---------- the hallway (data side) ----------
  assign dmem_addr  = alu_result;
  assign dmem_wdata = rs2_data;
  assign dmem_we    = ~reset & is_store;
  assign dmem_en    = ~reset & (is_load | is_store);

  // ---------- what goes into the pocket ----------
  wire [31:0] pc_plus4    = pc + 32'd4;
  wire [31:0] pc_plus_imm = pc + imm;

  always @(*) begin
    if (is_lui)                   wb_data = imm;
    else if (is_auipc)            wb_data = pc_plus_imm;
    else if (is_jal | is_jalr)    wb_data = pc_plus4;
    else if (is_load)             wb_data = dmem_rdata;
    else                          wb_data = alu_result;
  end

  // ---------- should we jump? ----------
  reg take_branch;
  always @(*) begin
    case (funct3)
      3'b000:  take_branch = alu_eq;
      3'b001:  take_branch = ~alu_eq;
      3'b100:  take_branch = alu_lt;
      3'b101:  take_branch = ~alu_lt;
      3'b110:  take_branch = alu_ltu;
      3'b111:  take_branch = ~alu_ltu;
      default: take_branch = 1'b0;
    endcase
  end

  wire branch_taken = is_branch & take_branch;

  // ---------- move the bookmark ----------
  always @(posedge clk) begin
    if (reset)
      pc <= 32'd0;
    else if (is_jal | branch_taken)
      pc <= pc_plus_imm;
    else if (is_jalr)
      pc <= {alu_result[31:1], 1'b0};
    else
      pc <= pc_plus4;
  end

endmodule