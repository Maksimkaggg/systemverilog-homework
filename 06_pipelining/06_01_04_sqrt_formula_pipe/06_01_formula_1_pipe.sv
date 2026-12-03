//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module formula_1_pipe (
    input clk,
    input rst,

    input        arg_vld,
    input [31:0] a,
    input [31:0] b,
    input [31:0] c,

    output        res_vld,
    output [31:0] res
);

  // Task:
  //
  // Implement a pipelined module formula_1_pipe that computes the result
  // of the formula defined in the file formula_1_fn.svh.
  //
  // The requirements:
  //
  // 1. The module formula_1_pipe has to be pipelined.
  //
  // It should be able to accept a new set of arguments a, b and c
  // arriving at every clock cycle.
  //
  // It also should be able to produce a new result every clock cycle
  // with a fixed latency after accepting the arguments.
  //
  // 2. Your solution should instantiate exactly 3 instances
  // of a pipelined isqrt module, which computes the integer square root.
  //
  // 3. Your solution should save dynamic power by properly connecting
  // the valid bits.
  //
  // You can read the discussion of this problem
  // in the article by Yuri Panchul published in
  // FPGA-Systems Magazine :: FSM :: Issue ALFA (state_0)
  // You can download this issue from https://fpga-systems.org/fsm#state_0

  logic [31:0] a_isqrt;
  logic a_isqrt_is_vld;
  logic [31:0] b_isqrt;
  logic b_isqrt_is_vld;
  logic [31:0] c_isqrt;
  logic c_isqrt_is_vld;


  isqrt unit_isqrt_1 (
      .clk(clk),
      .rst(rst),
      .x(a),
      .x_vld(arg_vld),
      .y(a_isqrt),
      .y_vld(a_isqrt_is_vld)
  );
  isqrt unit_isqrt_2 (
      .clk(clk),
      .rst(rst),
      .x(b),
      .x_vld(arg_vld),
      .y(b_isqrt),
      .y_vld(b_isqrt_is_vld)
  );
  isqrt unit_isqrt_3 (
      .clk(clk),
      .rst(rst),
      .x(c),
      .x_vld(arg_vld),
      .y(c_isqrt),
      .y_vld(c_isqrt_is_vld)
  );


  logic [31:0] res_comb;
  logic res_vld_comb;
  assign res_vld_comb = (a_isqrt_is_vld & b_isqrt_is_vld & c_isqrt_is_vld);
  assign res_comb = (a_isqrt + b_isqrt + c_isqrt);

  logic [31:0] res_r;
  always_ff @(posedge clk) begin
    if (rst) begin
      res_r <= '0;
    end else if (res_vld_comb) begin
      res_r <= res_comb;
    end
  end

  assign res = res_r;


  logic res_vld_r;
  always_ff @(posedge clk) begin
    if (rst) begin
      res_vld_r <= '0;
    end else begin
      res_vld_r <= res_vld_comb;
    end
  end

  assign res_vld = res_vld_r;
endmodule
