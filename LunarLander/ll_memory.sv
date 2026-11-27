// ============================================================================
// Module: ll_memory
// Description:
//   Memory module for the Lunar Lander game. Stores the current altitude,
//   velocity, fuel, and thrust values in registers.
//
//   Initializes the stored values to their corresponding parameters on
//   reset. Updates the registers on the rising edge of the clock when
//   the write enable signal is asserted. Otherwise, the registers retain
//   their previous values.
// ============================================================================

module ll_memory #(
    parameter ALTITUDE = 16'h4500,  // Initial altitude
    parameter VELOCITY = 16'h0000,  // Initial velocity
    parameter FUEL     = 16'h0800,  // Initial fuel
    parameter THRUST   = 16'h0005   // Initial thrust
)(
    input  logic clk,
    input  logic rst,
    input  logic wen,              // Memory write enable

    // Next values provided by the ALU and thrust input logic
    input  logic [15:0] alt_n,
    input  logic [15:0] vel_n,
    input  logic [15:0] fuel_n,
    input  logic [15:0] thrust_n,

    // Current values stored in memory
    output logic [15:0] alt,
    output logic [15:0] vel,
    output logic [15:0] fuel,
    output logic [15:0] thrust
);

    // ------------------------------------------------------------------------
    // Sequential Memory Update
    // ------------------------------------------------------------------------
    // Uses an active-high asynchronous reset to initialize the registers
    // without waiting for a clock edge. During normal operation, the
    // registers are updated only when wen is asserted.

    always_ff @(posedge clk or posedge rst) begin

        // Restore the initial game conditions on reset.
        if (rst) begin
            alt    <= ALTITUDE;
            vel    <= VELOCITY;
            fuel   <= FUEL;
            thrust <= THRUST;
        end

        // Store the next calculated values and user-selected thrust.
        else if (wen) begin
            alt    <= alt_n;
            vel    <= vel_n;
            fuel   <= fuel_n;
            thrust <= thrust_n;
        end

        // Retain previous values when wen is deasserted, allowing
        // the game state to remain frozen after a landing or crash.
    end

endmodule