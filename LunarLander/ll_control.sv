// ============================================================================
// Module: ll_control
// Description:
//   Control logic for the Lunar Lander game. Determines whether the lander
//   has successfully landed or crashed based on its altitude and velocity.
//
//   Controls the memory write enable to allow game updates during flight
//   and prevents further updates once a landing or crash has occurred.
//   The landing and crash conditions are maintained until reset.
// ============================================================================

module ll_control (
    input  logic clk,
    input  logic rst,
    input  logic [15:0] alt,
    input  logic [15:0] vel,
    output logic land,
    output logic crash,
    output logic wen          // Memory write enable
);

    // ------------------------------------------------------------------------
    // Internal Signal Declarations
    // ------------------------------------------------------------------------

    logic [15:0] alt_next;    // Predicted altitude after the next update
    logic land_n, crash_n;    // Next landing and crash states
    logic wen_n;              // Next memory write enable state


    // ------------------------------------------------------------------------
    // Altitude Prediction
    // ------------------------------------------------------------------------
    // Calculates the next altitude to determine whether the lander will
    // reach or pass ground level during the next update.
    // alt_next = alt + vel

    bcdaddsub4 a0 (
        .a(alt),
        .b(vel),
        .op(1'b0),
        .s(alt_next)
    );


    // ------------------------------------------------------------------------
    // Next State Control Logic
    // ------------------------------------------------------------------------
    // Determines the next landing, crash, and write enable states based
    // on the current game conditions.

    always_comb begin
        land_n  = land;
        crash_n = crash;
        wen_n   = 1'b0;

        // Clear all control outputs and disable memory updates on reset.
        if (rst) begin
            land_n  = 1'b0;
            crash_n = 1'b0;
            wen_n   = 1'b0;
        end

        // Maintain the final game state and prevent further memory
        // updates if the lander has already landed or crashed.
        else if (land || crash) begin
            land_n  = land;
            crash_n = crash;
            wen_n   = 1'b0;
        end

        // Check whether the predicted altitude is zero or negative.
        // A leading BCD digit of 9 indicates a negative altitude
        // within the expected operating range.
        else if ((alt_next == 16'h0000) || (alt_next[15:12] == 4'h9)) begin

            // A descent velocity below -30 causes a crash.
            // 9970 represents -30 in four-digit ten's complement BCD.
            if ((vel[15:12] == 4'h9) && (vel < 16'h9970)) begin
                crash_n = 1'b1;
                land_n  = 1'b0;
            end

            // Otherwise, the lander has reached the ground at an
            // acceptable velocity and successfully landed.
            else begin
                land_n  = 1'b1;
                crash_n = 1'b0;
            end

            // Disable further memory updates after ground contact.
            wen_n = 1'b0;
        end

        // Allow memory updates while the lander remains above ground
        // and neither terminal condition has been reached.
        else begin
            land_n  = 1'b0;
            crash_n = 1'b0;
            wen_n   = 1'b1;
        end
    end


    // ------------------------------------------------------------------------
    // Sequential State Update
    // ------------------------------------------------------------------------
    // Registers the calculated control states on the rising edge of clk.
    // An active-high asynchronous reset immediately clears all outputs
    // without waiting for a clock edge.

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            land  <= 1'b0;
            crash <= 1'b0;
            wen   <= 1'b0;
        end
        else begin
            land  <= land_n;
            crash <= crash_n;
            wen   <= wen_n;
        end
    end

endmodule