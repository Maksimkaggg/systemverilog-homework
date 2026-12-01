//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module sort_floats_using_fsm (
    input clk,
    input rst,

    input                   valid_in,
    input [0:2][FLEN - 1:0] unsorted,

    output logic                   valid_out,
    output logic [0:2][FLEN - 1:0] sorted,
    output logic                   err,
    output                         busy,

    // f_less_or_equal interface
    output logic [FLEN - 1:0] f_le_a,
    output logic [FLEN - 1:0] f_le_b,
    input                     f_le_res,
    input                     f_le_err
);

  // Task:
  // Implement a module that accepts three Floating-Point numbers and outputs them in the increasing order using FSM.
  //
  // Requirements:
  // The solution must have latency equal to the three clock cycles.
  // The solution should use the inputs and outputs to the single "f_less_or_equal" module.
  // The solution should NOT create instances of any modules.
  //
  // Notes:
  // res0 must be less or equal to the res1
  // res1 must be less or equal to the res1
  //
  // The FLEN parameter is defined in the "import/preprocessed/cvw/config-shared.vh" file
  // and usually equal to the bit width of the double-precision floating-point number, FP64, 64 bits.

  enum logic [2:0] {
    idle = 3'b000,
    a_less_b = 3'b001,
    b_less_c = 3'b010,
    a_less_c = 3'b011,
    result   = 3'b100,
    error    = 3'b101
  }
      state, new_state;

  always_ff @(posedge clk) begin
    if (rst) begin
      state <= idle;
    end else begin
      state <= new_state;
    end
  end

  logic a_less_b_r;
  logic b_less_c_r;
  logic a_less_c_r;
  always_ff @(posedge clk) begin
    if (rst) begin
      a_less_b_r <= '0;
    end else if ((state == a_less_b) & ~f_le_err) begin
      a_less_b_r <= f_le_res;
    end else if ((state == idle) && valid_in) begin
      a_less_b_r <= '0;
    end
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      b_less_c_r <= '0;
    end else if ((state == b_less_c) & ~f_le_err) begin
      b_less_c_r <= f_le_res;
    end else if ((state == idle) && valid_in) begin
      b_less_c_r <= '0;
    end
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      a_less_c_r <= '0;
    end else if ((state == a_less_c) & ~f_le_err) begin
      a_less_c_r <= f_le_res;
    end else if ((state == idle) && valid_in) begin
      a_less_c_r <= '0;
    end
  end

  assign busy = (state == a_less_b) || (state == b_less_c) || (state == a_less_c);
  assign sorted[0] = (a_less_b_r & a_less_c_r) ? unsorted[0] : (~a_less_b_r & b_less_c_r) ? unsorted[1] : unsorted[2] ;
  assign sorted[2] = (~a_less_b_r & ~a_less_c_r) ? unsorted[0] : (a_less_b_r & ~b_less_c_r) ? unsorted[1] : unsorted[2];
  assign sorted[1] = (a_less_b_r ^ a_less_c_r) ? unsorted[0] : (a_less_b_r == b_less_c_r) ? unsorted[1] : unsorted[2];
  always_comb begin
    valid_out = 1'b0;
    err = 1'b0;
    new_state = state;
    f_le_a = '0;
    f_le_b = '0;
    case (state)
      idle: if (valid_in) new_state = a_less_b;

      a_less_b: begin
        f_le_a = unsorted[0];
        f_le_b = unsorted[1];

        if (f_le_err) new_state = error;
        else new_state = b_less_c;
      end

      b_less_c: begin
        f_le_a = unsorted[1];
        f_le_b = unsorted[2];

        if (f_le_err) new_state = error;
        else new_state = a_less_c;
      end

      a_less_c: begin
        f_le_a = unsorted[0];
        f_le_b = unsorted[2];

        if (f_le_err) new_state = error;
        else new_state = result;
      end

      result: begin
        new_state = idle;
        valid_out = 1'b1;
      end

      error: begin
        err = 1'b1;
        valid_out = 1'b1;
        new_state = idle;
      end
    endcase
  end


endmodule
