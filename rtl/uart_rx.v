module uart_rx #(
  parameter CLKS_PER_BIT = 4
)(
  input            clk,
  input            reset,
  input            rx,
  output reg [7:0] data,
  output reg       valid
);

  localparam IDLE  = 2'd0;
  localparam START = 2'd1;
  localparam DATA  = 2'd2;
  localparam STOP  = 2'd3;

  reg [1:0]  state;
  reg [15:0] clk_cnt;
  reg [2:0]  bit_idx;

  always @(posedge clk) begin
    if (reset) begin
      state   <= IDLE;
      clk_cnt <= 16'd0;
      bit_idx <= 3'd0;
      data    <= 8'd0;
      valid   <= 1'b0;
    end else begin
      valid <= 1'b0;

      case (state)

        IDLE: begin
          clk_cnt <= 16'd0;
          bit_idx <= 3'd0;
          if (rx == 1'b0)
            state <= START;
        end

        START: begin
          if (clk_cnt == (CLKS_PER_BIT / 2) - 1) begin
            clk_cnt <= 16'd0;
            if (rx == 1'b0)
              state <= DATA;
            else
              state <= IDLE;
          end else begin
            clk_cnt <= clk_cnt + 16'd1;
          end
        end

        DATA: begin
          if (clk_cnt == CLKS_PER_BIT - 1) begin
            clk_cnt       <= 16'd0;
            data[bit_idx] <= rx;
            if (bit_idx == 3'd7)
              state <= STOP;
            else
              bit_idx <= bit_idx + 3'd1;
          end else begin
            clk_cnt <= clk_cnt + 16'd1;
          end
        end

        STOP: begin
          if (clk_cnt == CLKS_PER_BIT - 1) begin
            clk_cnt <= 16'd0;
            if (rx == 1'b1)
              valid <= 1'b1;
            state <= IDLE;
          end else begin
            clk_cnt <= clk_cnt + 16'd1;
          end
        end

      endcase
    end
  end

endmodule
