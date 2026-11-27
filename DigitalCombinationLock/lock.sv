// ============================================================================
// Project: Digital Combination Lock
// Description:
//   Implements a digital combination lock using an eight-bit binary sequence.
//   The user initially programs a combination using push-button inputs and
//   then attempts to unlock the system by entering the same sequence.
//
//   A finite state machine verifies each entered bit against the stored
//   combination. A correct sequence unlocks the system, while an incorrect
//   entry triggers an alarm. Seven-segment displays and LEDs indicate the
//   current security status and progress through the combination.
// ============================================================================


// State encodings for the combination lock FSM.
// LS0-LS7 represent the eight stages of combination verification.
typedef enum logic [3:0] {
  LS0=0, LS1=1, LS2=2, LS3=3, LS4=4, LS5=5, LS6=6, LS7=7,
  INIT=8, OPEN=9, ALARM=10
} state_t;

`default_nettype none


// ============================================================================
// Module: top
// Description:
//   Integrates the clock prescaler, key synchronizer, sequence shift
//   register, finite state machine, and display logic.
// ============================================================================

module top (
  // I/O ports
  input  logic hz100, reset,
  input  logic [20:0] pb,       // Push-button inputs
  output logic [7:0] left, right,
         ss7, ss6, ss5, ss4, ss3, ss2, ss1, ss0,
  output logic red, green, blue,

  // UART ports
  output logic [7:0] txdata,
  input  logic [7:0] rxdata,
  output logic txclk, rxclk,
  input  logic txready, rxready
);

  logic hzX;                    // Prescaled clock for flashing alarm LED
  logic [4:0] keycode;          // Encoded push-button input
  logic strobe;                // Synchronized button press signal
  logic [7:0] seq;             // Stored eight-bit combination
  logic [3:0] state;           // Current combination lock state


  // --------------------------------------------------------------------------
  // Clock Prescaler
  // --------------------------------------------------------------------------
  // Divides the 100 Hz input clock to generate a 1 Hz clock for the
  // flashing red LED during the alarm state.

  clock_psc c (
    .clk(hz100),
    .rst(reset),
    .lim(8'd49),
    .hzX(hzX)
  );


  // --------------------------------------------------------------------------
  // Key Synchronizer
  // --------------------------------------------------------------------------
  // Encodes the push-button inputs and generates a synchronized strobe
  // used to update the combination register and finite state machine.

  keysync k (
    .clk(hz100),
    .rst(reset),
    .keyin(pb[19:0]),
    .keyout(keycode),
    .keyclk(strobe)
  );


  // --------------------------------------------------------------------------
  // Combination Sequence Register
  // --------------------------------------------------------------------------
  // Allows the user to program the combination using buttons 0 and 1.
  // The sequence can only be modified while the system is in INIT.

  sequence_sr s (
    .clk(strobe),
    .rst(reset),
    .en(~|keycode[4:1] & state == INIT),
    .button(keycode[0]),
    .seq(seq)
  );

  // Display the stored combination on the right LEDs.
  assign right = seq;


  // --------------------------------------------------------------------------
  // Finite State Machine
  // --------------------------------------------------------------------------
  // Verifies the entered combination and determines the next security
  // state based on the stored sequence and button inputs.

  fsm f (
    .clk(strobe),
    .rst(reset),
    .keyout(keycode),
    .seq(seq),
    .state(state)
  );


  // --------------------------------------------------------------------------
  // Display Logic
  // --------------------------------------------------------------------------
  // Displays the current security status and combination entry progress
  // using the seven-segment displays and colored LEDs.

  display d (
    .hzX(hzX),
    .state(state),
    .ss({ss7, ss6, ss5, ss4, ss3, ss2, ss1, ss0}),
    .red(red),
    .green(green),
    .blue(blue)
  );

endmodule


// ============================================================================
// Module: clock_psc
// Description:
//   Clock prescaler that generates a slower clock from the input clock.
//   The output toggles whenever the counter reaches the specified limit.
//   A limit of zero bypasses the prescaler and passes the input clock
//   directly to the output.
// ============================================================================

module clock_psc (
  input logic clk,
  input logic rst,
  input logic [7:0] lim,       // Counter limit before output toggles
  output logic hzX
);

  logic [7:0] count;
  logic hzX_reg;               // Registered prescaled clock

  // Bypass the clock divider when the counter limit is zero.
  assign hzX = (lim == 0) ? clk : hzX_reg;


  // --------------------------------------------------------------------------
  // Counter and Clock Division
  // --------------------------------------------------------------------------
  // The output frequency is determined by:
  // f_out = f_in / (2 * (lim + 1))

  always_ff @(posedge clk or posedge rst) begin

    // Initialize the counter and output clock to zero.
    if (rst) begin
      hzX_reg <= 1'b0;
      count <= 8'b0;
    end
    else begin

      // Toggle the output clock and restart the counter at the limit.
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


// ============================================================================
// Module: keysync
// Description:
//   Encodes 20 push-button inputs into a five-bit binary keycode.
//   Uses a two-stage flip-flop synchronizer to synchronize the button
//   press signal with the input clock and reduce metastability risk.
// ============================================================================

module keysync (
  input logic clk,
  input logic rst,
  input logic [19:0] keyin,
  output logic [4:0] keyout,    // Binary encoding of the pressed button
  output logic keyclk          // Synchronized button press signal
);

  logic press;                 // Indicates that at least one button is pressed
  logic ff1, ff2;              // Two-stage synchronization registers

  // Detect whether any of the 20 push-button inputs are asserted.
  assign press = |keyin;


  // --------------------------------------------------------------------------
  // Push-Button Encoding
  // --------------------------------------------------------------------------
  // Each output bit is generated by ORing the button indices whose
  // binary representations contain a 1 in the corresponding position.
  // Assumes that only one button is pressed at a time.

  assign keyout[0] = keyin[1] | keyin[3] | keyin[5] | keyin[7] |
                     keyin[9] | keyin[11] | keyin[13] | keyin[15] |
                     keyin[17] | keyin[19];

  assign keyout[1] = keyin[2] | keyin[3] | keyin[6] | keyin[7] |
                     keyin[10] | keyin[11] | keyin[14] | keyin[15] |
                     keyin[18] | keyin[19];

  assign keyout[2] = keyin[4] | keyin[5] | keyin[6] | keyin[7] |
                     keyin[12] | keyin[13] | keyin[14] | keyin[15];

  assign keyout[3] = keyin[8] | keyin[9] | keyin[10] | keyin[11] |
                     keyin[12] | keyin[13] | keyin[14] | keyin[15];

  assign keyout[4] = keyin[16] | keyin[17] | keyin[18] | keyin[19];


  // --------------------------------------------------------------------------
  // Button Press Synchronization
  // --------------------------------------------------------------------------
  // Passes the button press signal through two sequential registers
  // to reduce the risk of metastability from asynchronous inputs.

  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      ff1 <= 1'b0;
      ff2 <= 1'b0;
    end
    else begin
      ff1 <= press;
      ff2 <= ff1;
    end
  end

  // Use the second synchronization stage as the output strobe.
  assign keyclk = ff2;

endmodule


// ============================================================================
// Module: sequence_sr
// Description:
//   Eight-bit shift register used to store the programmed combination.
//   When enabled, shifts the existing sequence toward the most significant
//   bit and inserts the newly entered binary value into the least
//   significant bit.
// ============================================================================

module sequence_sr (
  input logic clk,
  input logic rst,
  input logic en,              // Shift register enable
  input logic button,          // Binary value to insert into the sequence
  output logic [7:0] seq
);

  logic [7:0] next_seq;        // Sequence after the next shift operation


  // --------------------------------------------------------------------------
  // Sequential Register Update
  // --------------------------------------------------------------------------
  // Initializes the stored combination to zero on reset. Otherwise,
  // stores the next calculated sequence on the rising edge of clk.

  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      seq <= 8'b0;
    end
    else begin
      seq <= next_seq;
    end
  end


  // --------------------------------------------------------------------------
  // Shift Register Logic
  // --------------------------------------------------------------------------
  // Retains the stored combination when the enable signal is deasserted.
  // When enabled, shifts the sequence left and inserts the button value.

  always_comb begin
    next_seq = seq;

    if (en) begin
      if (button) begin
        next_seq = {seq[6:0], 1'b1};
      end
      else begin
        next_seq = {seq[6:0], 1'b0};
      end
    end
  end

endmodule


// ============================================================================
// Module: fsm
// Description:
//   Finite state machine responsible for verifying the entered combination.
//   Compares each entered binary value against the corresponding bit of
//   the stored sequence.
//
//   Advances through eight verification states when the entered values
//   are correct. An incorrect entry transitions the system to ALARM,
//   while eight consecutive correct entries transition the system to OPEN.
// ============================================================================

module fsm (
  input logic clk,
  input logic rst,
  input logic [4:0] keyout,
  input logic [7:0] seq,
  output logic [3:0] state
);

  state_t lockstate, n_lockstate;  // Current and next FSM states

  logic M;                       // Indicates a match with the expected bit
  logic R;                       // Indicates that button 16 is pressed


  // --------------------------------------------------------------------------
  // State Register
  // --------------------------------------------------------------------------
  // Initializes the system to INIT on an asynchronous reset. Otherwise,
  // updates the current state on the rising edge of clk.

  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      lockstate <= INIT;
    end
    else begin
      lockstate <= n_lockstate;
    end
  end

  assign state = lockstate;


  // --------------------------------------------------------------------------
  // Combination Verification
  // --------------------------------------------------------------------------
  // Uses the inverted lower three state bits to index the stored sequence.
  // LS0 compares against seq[7], while LS7 compares against seq[0].
  // M is asserted when the entered bit matches the expected sequence bit.

  assign M = (keyout[0] == seq[~lockstate[2:0]]) ? 1'b1 : 1'b0;;

  // Button 16 locks the system or restarts combination verification.
  assign R = (keyout == 5'd16) ? 1'b1 : 1'b0;


  // --------------------------------------------------------------------------
  // Next State Logic
  // --------------------------------------------------------------------------
  // Evaluates the current state, match signal, and restart signal to
  // determine the next state of the combination lock.
  // The wildcard bits allow transitions regardless of the match signal
  // when the restart button is pressed.

  always_comb begin
    casez ({lockstate, M, R})

        // Exit initialization and begin combination verification.
        {INIT, 1'b?, 1'b1}: n_lockstate = LS0;

        // Advance to the next verification state on a correct entry.
        {LS0, 1'b1, 1'b0}: n_lockstate = LS1;
        {LS1, 1'b1, 1'b0}: n_lockstate = LS2;
        {LS2, 1'b1, 1'b0}: n_lockstate = LS3;
        {LS3, 1'b1, 1'b0}: n_lockstate = LS4;
        {LS4, 1'b1, 1'b0}: n_lockstate = LS5;
        {LS5, 1'b1, 1'b0}: n_lockstate = LS6;
        {LS6, 1'b1, 1'b0}: n_lockstate = LS7;

        // Unlock the system after the eighth correct entry.
        {LS7, 1'b1, 1'b0}: n_lockstate = OPEN;

        // Relock the system when button 16 is pressed.
        {OPEN, 1'b?, 1'b1}: n_lockstate = LS0;

        // An incorrect entry at any verification stage triggers ALARM.
        {LS0, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS1, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS2, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS3, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS4, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS5, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS6, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS7, 1'b0, 1'b0}: n_lockstate = ALARM;

        // Restart combination verification without modifying the
        // stored sequence when button 16 is pressed.
        {LS1, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS2, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS3, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS4, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS5, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS6, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS7, 1'b?, 1'b1}: n_lockstate = LS0;

        // Maintain the current state when no transition applies.
        // The ALARM state can only be exited through a system reset.
        default: n_lockstate = lockstate;

    endcase
  end

endmodule


// ============================================================================
// Module: display
// Description:
//   Controls the seven-segment displays and colored LEDs based on the
//   current combination lock state.
//
//   Displays "SECURE" while the system is locked, "OPEN" when the correct
//   combination is entered, and "CALL 911" when the alarm is triggered.
//   Uses decimal points to indicate the current combination verification
//   stage and a prescaled clock to flash the red alarm LED.
// ============================================================================

module display (
  input logic hzX,              // Prescaled clock for flashing alarm LED
  input logic [3:0] state,
  output logic [63:0] ss,       // Combined outputs for eight seven-segment displays
  output logic red,
  output logic green,
  output logic blue
);


  // --------------------------------------------------------------------------
  // Security Status Display
  // --------------------------------------------------------------------------
  // Assigns seven-segment character patterns and LED outputs according
  // to the current FSM state.

  always_comb begin
    case (state)

        // Locked state: Display "SECURE" and enable the blue LED.
        LS0, LS1, LS2, LS3, LS4, LS5, LS6, LS7: begin
            ss = 64'b01101101_01111001_00111001_00111110_01010000_01111001;

            // Select the decimal point corresponding to the current
            // combination verification stage.
            ss[(7 - state)*8 + 7] = 1'b1;

            red = 1'b0;
            green = 1'b0;
            blue = 1'b1;
        end

        // Initialization state: Disable all displays and LEDs while
        // the user programs the combination.
        INIT: begin
            ss = 64'b0;
            red = 1'b0;
            green = 1'b0;
            blue = 1'b0;
        end

        // Unlocked state: Display "OPEN" and enable the green LED.
        OPEN: begin
            ss = 64'b00111111_01110011_01111001_01010100;
            red = 1'b0;
            green = 1'b1;
            blue = 1'b0;
        end

        // Alarm state: Display "CALL 911" and flash the red LED
        // using the prescaled clock.
        ALARM: begin
            ss = 64'b00111001_01110111_00111000_00111000_00000000_01100111_00000110_00000110;
            red = hzX;
            green = 1'b0;
            blue = 1'b0;
        end

        // Disable all displays and LEDs for undefined states.
        default: begin
            ss = 64'b0;
            red = 1'b0;
            green = 1'b0;
            blue = 1'b0;
        end

    endcase
  end

endmodule