//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module formula_1_impl_2_fsm (
    input clk,
    input rst,

    input        arg_vld,
    input [31:0] a,
    input [31:0] b,
    input [31:0] c,

    output logic        res_vld,
    output logic [31:0] res,

    // isqrt interface

    output logic        isqrt_1_x_vld,
    output logic [31:0] isqrt_1_x,

    input        isqrt_1_y_vld,
    input [15:0] isqrt_1_y,

    output logic        isqrt_2_x_vld,
    output logic [31:0] isqrt_2_x,

    input        isqrt_2_y_vld,
    input [15:0] isqrt_2_y
);

  // Task:
  // Implement a module that calculates the formula from the `formula_1_fn.svh` file
  // using two instances of the isqrt module in parallel.
  //
  // Design the FSM to calculate an answer and provide the correct `res` value
  //
  // You can read the discussion of this problem
  // in the article by Yuri Panchul published in
  // FPGA-Systems Magazine :: FSM :: Issue ALFA (state_0)
  // You can download this issue from https://fpga-systems.org/fsm#state_0
  enum logic [2:0] {
    idle = 3'b000,
    load_isqrt_1_2 = 3'b001,
    save_1_2 = 3'b010,
    load_isqrt_3 = 3'b011,
    res_1_2_3 = 3'b100
  }
      state, new_state;

  logic [31:0] save_r_1_2;
  always_ff @(posedge clk) begin
    if (rst) begin
      state <= idle;
    end else begin
      state <= new_state;
    end
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      save_r_1_2 <= '0;
    end else if ((state == save_1_2) & isqrt_1_y_vld & isqrt_2_y_vld) begin
      save_r_1_2 <= isqrt_1_y + isqrt_2_y;
    end
  end
  logic [31:0] res_r;
  always_ff @(posedge clk) begin
    if (rst) begin
      res_r <= '0;
    end else if ((state == res_1_2_3) & isqrt_1_y_vld) begin
      res_r <= save_r_1_2 + isqrt_1_y;
    end
  end
  logic res_vld_r;
  always_ff @(posedge clk) begin
    if (rst) begin
      res_vld_r <= '0;
    end else if ((state == res_1_2_3) & isqrt_1_y_vld) begin
      res_vld_r <= 1'b1;
    end else begin
      res_vld_r <= '0;
    end
  end
  assign res_vld = res_vld_r;
  assign res = res_r;
  always_comb begin
    isqrt_1_x_vld = '0;
    isqrt_1_x     = '0;

    isqrt_2_x_vld = '0;
    isqrt_2_x     = '0;
    new_state     = state;

    case (state)
      idle: if (arg_vld) new_state = load_isqrt_1_2;
      load_isqrt_1_2: begin
        isqrt_1_x_vld = 1'b1;
        isqrt_1_x = a;
        isqrt_2_x_vld = 1'b1;
        isqrt_2_x = b;
        new_state = save_1_2;
      end
      save_1_2:
      if (isqrt_1_y_vld & isqrt_2_y_vld) begin
        new_state = load_isqrt_3;
      end
      load_isqrt_3: begin
        isqrt_1_x_vld = 1'b1;
        isqrt_1_x = c;
        new_state = res_1_2_3;
      end
      res_1_2_3:
      if (isqrt_1_y_vld) begin
        new_state = idle;
      end
    endcase

  end

endmodule
