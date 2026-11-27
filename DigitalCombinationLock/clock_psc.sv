// ============================================================================
// Module: clock_psc
// Description:
//   Clock prescaler that generates a lower-frequency clock from the input
//   clock using an eight-bit counter and a configurable counter limit.
//
//   The output clock toggles each time the counter reaches the specified
//   limit. If the limit is zero, the prescaler is bypassed and the input
//   clock is passed directly to the output.
// ============================================================================

module clock_psc (
  input logic clk,
  input logic rst,
  input logic [7:0] lim,       // Counter limit before the output toggles
  output logic hzX             // Prescaled output clock
);

  logic [7:0] count;
  logic hzX_reg;               // Registered clock before bypass selection


  // --------------------------------------------------------------------------
  // Clock Bypass Logic
  // --------------------------------------------------------------------------
  // Passes the input clock directly to the output when lim is zero.
  // Otherwise, uses the registered prescaled clock.

  assign hzX = (lim == 0) ? clk : hzX_reg;


  // --------------------------------------------------------------------------
  // Counter and Clock Division
  // --------------------------------------------------------------------------
  // Increments the counter on each rising edge of the input clock.
  // When the counter reaches lim, the output clock toggles and the
  // counter restarts from zero.
  //
  // For lim > 0, the output frequency is determined by:
  // f_out = f_in / (2 * (lim + 1))

  always_ff @(posedge clk or posedge rst) begin

    // Initialize the counter and registered clock to zero using
    // an active-high asynchronous reset.
    if (rst) begin
      hzX_reg <= 1'b0;
      count <= 8'b0;
    end
    else begin

      // Toggle the registered clock and restart the counter when
      // the specified limit is reached.
      if (count == lim) begin
        hzX_reg <= ~hzX_reg;
        count <= 8'b0;
      end

      // Continue counting until the limit is reached.
      else begin
        count <= count + 1'b1;
      end
    end
  end

endmodule