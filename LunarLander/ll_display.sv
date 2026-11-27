// ============================================================================
// Module: ll_display
// Description:
//   Display logic for the Lunar Lander game. Allows the user to select
//   between displaying altitude, velocity, fuel, and thrust using the
//   display control inputs.
//
//   Converts BCD values into seven-segment display outputs, removes
//   unnecessary leading zeros, and displays a negative sign for negative
//   velocity values. The red and green LEDs indicate the final landing
//   condition of the lunar lander.
// ============================================================================

module ll_display (
    input  logic clk,
    input  logic rst,
    input  logic land,
    input  logic crash,
    input  logic [3:0] disp_ctrl,  // One-hot display selection signal
    input  logic [15:0] alt,
    input  logic [15:0] vel,
    input  logic [15:0] fuel,
    input  logic [15:0] thrust,

    // Seven-segment display outputs
    output logic [7:0] ss7,
    output logic [7:0] ss6,
    output logic [7:0] ss5,
    output logic [7:0] ss3,
    output logic [7:0] ss2,
    output logic [7:0] ss1,
    output logic [7:0] ss0,

    output logic red,
    output logic green
);

    // ------------------------------------------------------------------------
    // Internal Signal Declarations
    // ------------------------------------------------------------------------

    logic [1:0] mode, mode_n;     // Current and next display modes
    logic [15:0] val_raw;         // Selected BCD value before sign conversion
    logic [15:0] val_disp;        // BCD value passed to the display decoders
    logic [15:0] vel_mag;         // Magnitude of negative velocity
    logic neg;                    // Indicates negative velocity
    logic en3, en2, en1;          // Digit enables for leading zero suppression

    // Decoded seven-segment patterns before sign and decimal point handling
    logic [6:0] ss3_num, ss2_num, ss1_num, ss0_num;

    // Display mode encodings
    localparam [1:0] MODE_ALT = 2'd0;
    localparam [1:0] MODE_VEL = 2'd1;
    localparam [1:0] MODE_FUEL = 2'd2;
    localparam [1:0] MODE_THRUST = 2'd3;


    // ------------------------------------------------------------------------
    // Velocity Magnitude Calculation
    // ------------------------------------------------------------------------
    // Subtracts velocity from zero using BCD subtraction to obtain the
    // positive magnitude when velocity is negative.
    // vel_mag = 0 - vel

    bcdaddsub4 mag0 (
        .a(16'h0000),
        .b(vel),
        .op(1'b1),
        .s(vel_mag)
    );


    // ------------------------------------------------------------------------
    // Display Mode Selection
    // ------------------------------------------------------------------------
    // Determines the next display mode based on disp_ctrl.
    // Maintains the current mode when no display button is selected.
    // Higher control bits take priority if multiple bits are asserted.

    always_comb begin
        mode_n = mode;

        if (disp_ctrl[3]) mode_n = MODE_ALT;
        else if (disp_ctrl[2]) mode_n = MODE_VEL;
        else if (disp_ctrl[1]) mode_n = MODE_FUEL;
        else if (disp_ctrl[0]) mode_n = MODE_THRUST;
    end


    // ------------------------------------------------------------------------
    // Display Mode Register
    // ------------------------------------------------------------------------
    // Stores the selected display mode on the rising edge of clk.
    // Defaults to displaying altitude on an asynchronous reset.

    always_ff @(posedge clk or posedge rst) begin
        if (rst) mode <= MODE_ALT;
        else mode <= mode_n;
    end


    // ------------------------------------------------------------------------
    // Display Value and Label Selection
    // ------------------------------------------------------------------------
    // Selects the corresponding BCD value and assigns the seven-segment
    // character patterns for the three-letter display label.
    // The selected label is displayed on ss7, ss6, and ss5.

    always_comb begin
        case (mode)

            // Display altitude with the label "ALT".
            MODE_ALT: begin
                val_raw = alt;
                ss7 = 8'b01110111;
                ss6 = 8'b00111000;
                ss5 = 8'b01111000;
            end

            // Display velocity with the label "VEL".
            MODE_VEL: begin
                val_raw = vel;
                ss7 = 8'b00111110;
                ss6 = 8'b01111001;
                ss5 = 8'b00111000;
            end

            // Display fuel with the label "GAS".
            MODE_FUEL: begin
                val_raw = fuel;
                ss7 = 8'b01101111;
                ss6 = 8'b01110111;
                ss5 = 8'b01101101;
            end

            // Display thrust with the label "THR".
            default: begin
                val_raw = thrust;
                ss7 = 8'b01111000;
                ss6 = 8'b01110110;
                ss5 = 8'b01010000;
            end
        endcase
    end


    // ------------------------------------------------------------------------
    // Negative Velocity Handling
    // ------------------------------------------------------------------------
    // A leading BCD digit of 9 indicates a negative velocity within
    // the expected operating range of ten's complement BCD arithmetic.
    // Displays the magnitude rather than the ten's complement value.
    // Negative sign handling is only applied in velocity mode.

    assign neg = (mode == MODE_VEL) && (val_raw[15:12] == 4'h9);
    assign val_disp = neg ? vel_mag : val_raw;


    // ------------------------------------------------------------------------
    // Leading Zero Suppression
    // ------------------------------------------------------------------------
    // Disables unnecessary leading zero digits while preserving zeros
    // within the displayed number. The least significant digit remains
    // enabled so that a value of zero is always displayed.

    always_comb begin
        en3 = 1'b1;
        en2 = 1'b1;
        en1 = 1'b1;

        // For non-negative values, disable each digit only if it and
        // all more significant digits are zero.
        if (!neg) begin
            if (val_disp[15:12] == 4'h0)
                en3 = 1'b0;

            if ((val_disp[15:12] == 4'h0) && 
                (val_disp[11:8] == 4'h0))
                en2 = 1'b0;

            if ((val_disp[15:12] == 4'h0) && 
                (val_disp[11:8] == 4'h0) && 
                (val_disp[7:4] == 4'h0))
                en1 = 1'b0;
        end

        // For negative values, reserve the most significant display
        // for the negative sign and suppress leading zeros in the
        // remaining numeric displays.
        else begin
            en3 = 1'b0;

            if (val_disp[11:8] == 4'h0)
                en2 = 1'b0;

            if ((val_disp[11:8] == 4'h0) && 
                (val_disp[7:4] == 4'h0))
                en1 = 1'b0;
        end
    end


    // ------------------------------------------------------------------------
    // Seven-Segment Decoders
    // ------------------------------------------------------------------------
    // Converts each four-bit BCD digit into its corresponding seven-segment
    // pattern. The enable inputs control leading zero suppression.

    ssdec d0 (
        .in(val_disp[3:0]),
        .enable(1'b1),
        .out(ss0_num)
    );

    ssdec d1 (
        .in(val_disp[7:4]),
        .enable(en1),
        .out(ss1_num)
    );

    ssdec d2 (
        .in(val_disp[11:8]),
        .enable(en2),
        .out(ss2_num)
    );

    ssdec d3 (
        .in(val_disp[15:12]),
        .enable(en3),
        .out(ss3_num)
    );


    // ------------------------------------------------------------------------
    // Seven-Segment Output Logic
    // ------------------------------------------------------------------------
    // Extends each seven-segment pattern to eight bits with the decimal
    // point disabled. Replaces the most significant numeric digit with
    // a negative sign when displaying negative velocity.

    always_comb begin
        ss0 = {1'b0, ss0_num};
        ss1 = {1'b0, ss1_num};
        ss2 = {1'b0, ss2_num};

        // Enable only the middle segment to display a negative sign.
        if (neg) ss3 = {1'b0, 7'b1000000};
        else ss3 = {1'b0, ss3_num};
    end


    // ------------------------------------------------------------------------
    // Landing Status Indicators
    // ------------------------------------------------------------------------
    // Connects the landing and crash signals to their corresponding LEDs.

    assign green = land;
    assign red   = crash;

endmodule