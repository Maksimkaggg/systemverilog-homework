// //----------------------------------------------------------------------------
// // Example
// //----------------------------------------------------------------------------

module serial_comparator_least_significant_first (
    input  clk,
    input  rst,
    input  a,
    input  b,
    output a_less_b,
    output a_eq_b,
    output a_greater_b
);

  logic prev_a_eq_b, prev_a_less_b;

  assign a_eq_b      = prev_a_eq_b & (a == b);
  assign a_less_b    = (~a & b) | (a == b & prev_a_less_b);
  assign a_greater_b = (~a_eq_b) & (~a_less_b);

  always_ff @(posedge clk)
    if (rst) begin
      prev_a_eq_b   <= '1;
      prev_a_less_b <= '0;
    end else begin
      prev_a_eq_b   <= a_eq_b;
      prev_a_less_b <= a_less_b;
    end

endmodule

//----------------------------------------------------------------------------
// Task
//----------------------------------------------------------------------------

module serial_comparator_most_significant_first (
    input  logic clk,
    input  logic rst,
    input  logic a,
    input  logic b,
    output logic a_less_b,
    output logic a_eq_b,
    output logic a_greater_b
);

  // Task:
  // Implement a module that compares two numbers in a serial manner.
  // The module inputs a and b are 1-bit digits of the numbers
  // and most significant bits are first.
  // The module outputs a_less_b, a_eq_b, and a_greater_b
  // should indicate whether a is less than, equal to, or greater than b, respectively.
  // The module should also use the clk and rst inputs.
  //
  // See the testbench for the output format ($display task).
  logic a_less_b_prev;
  logic a_eq_b_prev;
  logic a_greater_b_prev;
  assign a_less_b = (a_less_b_prev) | (a_eq_b_prev) & (a < b);
  assign a_eq_b = (a_eq_b_prev) & (a == b);
  assign a_greater_b = (~a_eq_b) & (~a_less_b);


  always_ff @(posedge clk) begin
    if (rst) begin
      a_less_b_prev <= '0;
    end else begin
      a_less_b_prev <= a_less_b;
    end
  end


  always_ff @(posedge clk) begin
    if (rst) begin
      a_eq_b_prev <= '1;
    end else begin
      a_eq_b_prev <= a_eq_b;
    end
  end
endmodule
