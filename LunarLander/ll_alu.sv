// ============================================================================
// Module: ll_alu
// Description:
//   Arithmetic logic unit for the Lunar Lander game. Calculates the next
//   altitude, velocity, and fuel values using BCD addition and subtraction.
//
//   Accounts for gravitational acceleration, user-controlled thrust, and
//   fuel consumption. Prevents altitude and fuel from becoming negative
//   and disables effective thrust when no fuel remains.
// ============================================================================

module ll_alu #(
    parameter GRAVITY = 16'h0005  // Gravitational acceleration per update
)(
    input  logic [15:0] alt,
    input  logic [15:0] vel,
    input  logic [15:0] fuel,
    input  logic [15:0] thrust,

    // Next values to be stored in memory
    output logic [15:0] alt_n,
    output logic [15:0] vel_n,
    output logic [15:0] fuel_n
);

    // ------------------------------------------------------------------------
    // Internal Signal Declarations
    // ------------------------------------------------------------------------

    logic [15:0] alt_c;       // Calculated altitude before boundary checks
    logic [15:0] vel_g;       // Velocity after applying gravity
    logic [15:0] thrust_eff;  // Effective thrust based on fuel availability
    logic [15:0] vel_c;       // Calculated velocity after gravity and thrust
    logic [15:0] fuel_c;      // Calculated fuel before boundary checks


    // ------------------------------------------------------------------------
    // Altitude Calculation
    // ------------------------------------------------------------------------
    // Calculates the next altitude by adding the current velocity.
    // A negative velocity causes the altitude to decrease.
    // alt_c = alt + vel

    bcdaddsub4 a0 (
        .a(alt),
        .b(vel),
        .op(1'b0),
        .s(alt_c)
    );


    // ------------------------------------------------------------------------
    // Effective Thrust Calculation
    // ------------------------------------------------------------------------
    // Thrust is only applied when fuel remains. If the fuel is depleted,
    // effective thrust is set to zero regardless of the user input.

    assign thrust_eff = (fuel == 16'h0000) ? 16'h0000 : thrust;


    // ------------------------------------------------------------------------
    // Velocity Calculation
    // ------------------------------------------------------------------------
    // Subtracts gravity from the current velocity before adding the
    // effective thrust.
    // vel_c = vel - GRAVITY + thrust_eff

    bcdaddsub4 a1 (
        .a(vel),
        .b(GRAVITY),
        .op(1'b1),
        .s(vel_g)
    );

    bcdaddsub4 a2 (
        .a(vel_g),
        .b(thrust_eff),
        .op(1'b0),
        .s(vel_c)
    );


    // ------------------------------------------------------------------------
    // Fuel Calculation
    // ------------------------------------------------------------------------
    // Determines the remaining fuel by subtracting the current thrust
    // from the available fuel.
    // fuel_c = fuel - thrust

    bcdaddsub4 a3 (
        .a(fuel),
        .b(thrust),
        .op(1'b1),
        .s(fuel_c)
    );


    // ------------------------------------------------------------------------
    // Output and Boundary Logic
    // ------------------------------------------------------------------------
    // Assigns the calculated values to the outputs by default.
    // Checks for zero or negative altitude and fuel using the most
    // significant BCD digit, where 9 indicates a negative result
    // within the expected operating range.

    always_comb begin
        alt_n  = alt_c;
        vel_n  = vel_c;
        fuel_n = fuel_c;

        // Set altitude and velocity to zero when the lander reaches
        // or passes ground level.
        if ((alt_c == 16'h0000) || (alt_c[15:12] == 4'h9)) begin
            alt_n = 16'h0000;
            vel_n = 16'h0000;
        end

        // Prevent the remaining fuel from becoming negative when
        // the requested thrust exceeds the available fuel.
        if ((fuel_c == 16'h0000) || (fuel_c[15:12] == 4'h9)) begin
            fuel_n = 16'h0000;
        end
    end

endmodule