//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module formula_2_fsm (
    input clk,
    input rst,

    input        arg_vld,
    input [31:0] a,
    input [31:0] b,
    input [31:0] c,

    output logic        res_vld,
    output logic [31:0] res,

    // isqrt interface

    output logic        isqrt_x_vld,
    output logic [31:0] isqrt_x,

    input        isqrt_y_vld,
    input [15:0] isqrt_y
);
  // Task:
  // Implement a module that calculates the formula from the `formula_2_fn.svh` file
  // using only one instance of the isqrt module.
  //
  // Design the FSM to calculate answer step-by-step and provide the correct `res` value
  //
  // You can read the discussion of this problem
  // in the article by Yuri Panchul published in
  // FPGA-Systems Magazine :: FSM :: Issue ALFA (state_0)
  // You can download this issue from https://fpga-systems.org/fsm#state_0

  enum logic [2:0] {
    idle = 3'b000,
    load_3 = 3'b001,
    save_3 = 3'b010,
    load_3_2 = 3'b011,
    save_3_2 = 3'b100,
    load_3_2_1 = 3'b101,
    res_3_2_1 = 3'b110
  }
      state, new_state;

  always_ff @(posedge clk) begin
    if (rst) begin
      state <= idle;
    end else begin
      state <= new_state;
    end
  end

  logic [31:0] save_3_r;
  always_ff @(posedge clk) begin
    if (rst) begin
      save_3_r <= '0;
    end else if ((state == save_3) & isqrt_y_vld) begin
      save_3_r <= isqrt_y;
    end
  end

  logic flag_1;
  always_ff @(posedge clk) begin
    if (rst) begin
      flag_1 <= '0;
    end else if ((state == save_3) & isqrt_y_vld) begin
      flag_1 <= 1'b1;
    end
  end

  logic [31:0] save_3_2_r;
  always_ff @(posedge clk) begin
    if (rst) begin
      save_3_2_r <= '0;
    end else if ((state == save_3_2) & isqrt_y_vld) begin
      save_3_2_r <= isqrt_y;
    end
  end

  logic flag_2;
  always_ff @(posedge clk) begin
    if (rst) begin
      flag_2 <= '0;
    end else if ((state == save_3_2) & isqrt_y_vld) begin
      flag_2 <= '1;
    end
  end

  logic [31:0] res_r;
  always_ff @(posedge clk) begin
    if (rst) begin
      res_r <= '0;
    end else if ((state == res_3_2_1) & isqrt_y_vld) begin
      res_r <= isqrt_y;
    end
  end

  logic res_vld_r;
  always_ff @(posedge clk) begin
    if (rst) begin
      res_vld_r <= '0;
    end else if ((state == res_3_2_1) & isqrt_y_vld) begin
      res_vld_r <= 1'b1;
    end else begin
      res_vld_r <= '0;
    end
  end

  assign res_vld = res_vld_r;
  assign res = res_r;
  always_comb begin
    isqrt_x_vld = '0;
    isqrt_x = '0;
    new_state = state;

    case (state)
      idle: if (arg_vld) new_state = load_3;
      load_3: begin
        isqrt_x_vld = 1'b1;
        isqrt_x = c;
        new_state = save_3;
      end
      save_3: if (isqrt_y_vld) new_state = load_3_2;
      load_3_2:
      if (flag_1) begin
        isqrt_x_vld = 1'b1;
        isqrt_x = (b + save_3_r);
        new_state = save_3_2;
      end
      save_3_2: if (isqrt_y_vld) new_state = load_3_2_1;
      load_3_2_1:
      if (flag_2) begin
        isqrt_x_vld = 1'b1;
        isqrt_x = (a + save_3_2_r);
        new_state = res_3_2_1;
      end
      res_3_2_1: if (isqrt_y_vld) new_state = idle;
    endcase
  end

endmodule
