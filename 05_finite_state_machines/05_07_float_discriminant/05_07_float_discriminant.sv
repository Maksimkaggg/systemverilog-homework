//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module float_discriminant (
    input clk,
    input rst,

    input              arg_vld,
    input [FLEN - 1:0] a,
    input [FLEN - 1:0] b,
    input [FLEN - 1:0] c,

    output logic              res_vld,
    output logic [FLEN - 1:0] res,
    output logic              res_negative,
    output logic              err,

    output logic busy
);

  // Task:
  // Implement a module that accepts three Floating-Point numbers and outputs their discriminant.
  // The resulting value res should be calculated as a discriminant of the quadratic polynomial.
  // That is, res = b^2 - 4ac == b*b - 4*a*c
  //
  // Note:
  // If any argument is not a valid number, that is NaN or Inf, the "err" flag should be set.
  //
  // The FLEN parameter is defined in the "import/preprocessed/cvw/config-shared.vh" file
  // and usually equal to the bit width of the double-precision floating-point number, FP64, 64 bits.

  enum logic [2:0] {
    idle = 3'b000,
    mult_b_b = 3'b001,
    mult_a_4 = 3'b010,
    mult_c_a_4 = 3'b011,
    sub = 3'b100,
    error = 3'b101,
    result = 3'b110
  }
      state, new_state;

  always_ff @(posedge clk) begin
    if (rst) begin
      state <= idle;
    end else begin
      state <= new_state;
    end
  end

  logic [FLEN - 1:0] mult_operand_1;
  logic [FLEN - 1:0] mult_operand_2;
  logic [FLEN - 1:0] mult_res;
  logic down_valid_mult;
  logic busy_mult;
  logic error_mult;
  logic up_valid_mult;
  f_mult unit_mult (
      .clk(clk),
      .rst(rst),
      .a(mult_operand_1),
      .b(mult_operand_2),
      .up_valid(up_valid_mult),
      .res(mult_res),
      .down_valid(down_valid_mult),
      .busy(busy_mult),
      .error(error_mult)
  );


  logic [FLEN - 1:0] sub_operand_1;
  logic [FLEN - 1:0] sub_operand_2;
  logic [FLEN - 1:0] sub_res_w;
  logic down_valid_sub;
  logic busy_sub;
  logic error_sub;
  logic up_valid_sub;
  f_sub unit_sub (
      .clk(clk),
      .rst(rst),
      .a(sub_operand_1),
      .b(sub_operand_2),
      .up_valid(up_valid_sub),
      .res(sub_res_w),
      .down_valid(down_valid_sub),
      .busy(busy_sub),
      .error(error_sub)
  );


  logic [2*FLEN - 1:0] res_mult_b_b;
  always_ff @(posedge clk) begin
    if (rst) begin
      res_mult_b_b <= '0;
    end else if ((state == mult_b_b) && down_valid_mult) begin
      res_mult_b_b <= mult_res;
    end
  end

  logic [2*FLEN - 1:0] res_mult_a_4;
  always_ff @(posedge clk) begin
    if (rst) begin
      res_mult_a_4 <= '0;
    end else if ((state == mult_a_4) && down_valid_mult) begin
      res_mult_a_4 <= mult_res;
    end
  end

  logic [2*FLEN - 1:0] res_mult_c_a_4;
  always_ff @(posedge clk) begin
    if (rst) begin
      res_mult_c_a_4 <= '0;
    end else if ((state == mult_c_a_4) && down_valid_mult) begin
      res_mult_c_a_4 <= mult_res;
    end
  end

  logic [FLEN - 1:0] res_sub;
  always_ff @(posedge clk) begin
    if (rst) begin
      res_sub <= '0;
    end else if ((state == sub) && down_valid_sub) begin
      res_sub <= sub_res_w;
    end
  end
  logic [2:0] state_prev;

  always_ff @(posedge clk) begin
    if (rst) state_prev <= idle;
    else state_prev <= state;
  end

  assign up_valid_mult =
    ((state == mult_b_b)    && (state_prev != mult_b_b)) ||
    ((state == mult_a_4)    && (state_prev != mult_a_4)) ||
    ((state == mult_c_a_4)  && (state_prev != mult_c_a_4));

  assign up_valid_sub = (state == sub) && (state_prev != sub);

  logic [1:0] operation;
  localparam MULT = 2'b00;
  localparam MULT_B_B = 2'b00;
  localparam MULT_A_4 = 2'b01;
  localparam MULT_C_A_4 = 2'b10;
  localparam SUB = 2'b01;
  logic [1:0] mult;
  always_comb begin
    mult_operand_1 = '0;
    mult_operand_2 = '0;
    sub_operand_1  = '0;
    sub_operand_2  = '0;
    case (operation)
      MULT:
      case (mult)
        MULT_B_B: begin
          mult_operand_1 = b;
          mult_operand_2 = b;
        end
        MULT_A_4: begin
          mult_operand_1 = a;
          mult_operand_2 = 64'h4010000000000000;
        end
        MULT_C_A_4: begin
          mult_operand_1 = c;
          mult_operand_2 = res_mult_a_4;
        end
      endcase
      SUB: begin
        sub_operand_1 = res_mult_b_b;
        sub_operand_2 = res_mult_c_a_4;
      end
    endcase
  end

  always_comb begin
    res = '0;
    res_negative = '0;
    new_state = state;
    res_vld = '0;
    err = '0;
    operation = 2'b10;
    mult = 2'b11;
    case (state)
      idle: if (arg_vld) new_state = mult_b_b;
      mult_b_b: begin
        operation = MULT;
        mult = MULT_B_B;
        if (error_mult) new_state = error;
        else if (down_valid_mult) new_state = mult_a_4;
      end
      mult_a_4: begin
        operation = MULT;
        mult = MULT_A_4;
        if (error_mult) new_state = error;
        else if (down_valid_mult) new_state = mult_c_a_4;
      end
      mult_c_a_4: begin
        operation = MULT;
        mult = MULT_C_A_4;
        if (error_mult) new_state = error;
        else if (down_valid_mult) new_state = sub;
      end
      sub: begin
        operation = SUB;
        if (error_sub) new_state = error;
        else if (down_valid_sub) new_state = result;
      end
      error: begin
        err = 1'b1;
        res_vld = 1'b1;
        new_state = idle;
      end
      result: begin
        res_negative = res_sub[FLEN-1];
        res_vld = 1'b1;
        res = res_sub;
        new_state = idle;
      end
    endcase

  end
  assign busy = busy_mult | busy_sub;


endmodule
