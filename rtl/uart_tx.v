module uart_tx #(
  parameter CLKS_PER_BIT = 4
)(
  input        clk,
  input        reset,
  input        start,
  input  [7:0] data,
  output reg   tx,
  output       busy
);

  reg [9:0]  shifter;
  reg [3:0]  bit_idx;
  reg [15:0] clk_cnt;
  reg        sending;

  assign busy = sending;

  always @(posedge clk) begin
    if (reset) begin
      tx      <= 1'b1;
      sending <= 1'b0;
      clk_cnt <= 16'd0;
      bit_idx <= 4'd0;
      shifter <= 10'h3FF;
    end else begin
      if (!sending) begin
        tx <= 1'b1;
        if (start) begin
          shifter <= {1'b1, data, 1'b0};
          tx      <= 1'b0;
          sending <= 1'b1;
          clk_cnt <= 16'd0;
          bit_idx <= 4'd0;
        end
      end else begin
        if (clk_cnt == CLKS_PER_BIT - 1) begin
          clk_cnt <= 16'd0;
          if (bit_idx == 4'd9) begin
            sending <= 1'b0;
            tx      <= 1'b1;
          end else begin
            bit_idx <= bit_idx + 4'd1;
            tx      <= shifter[bit_idx + 1];
          end
        end else begin
          clk_cnt <= clk_cnt + 16'd1;
        end
      end
    end
  end

endmodule