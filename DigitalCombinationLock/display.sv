// ============================================================================
// Module: display
// Description:
//   Controls the seven-segment displays and colored LEDs for the digital
//   combination lock based on the current state of the FSM.
//
//   Displays "SECURE" while the system is locked, "OPEN" when the correct
//   combination is entered, and "CALL 911" when an incorrect entry triggers
//   the alarm. Decimal points indicate the current stage of combination
//   verification, and a prescaled clock is used to flash the red alarm LED.
// ============================================================================


// State encodings for combination verification:
// LS0-LS7: Eight stages of combination verification
// INIT:    Initial combination programming
// OPEN:    Successfully unlocked
// ALARM:   Incorrect combination entered

typedef enum logic [3:0] {
  LS0=0, LS1=1, LS2=2, LS3=3, LS4=4, LS5=5, LS6=6, LS7=7,
  INIT=8, OPEN=9, ALARM=10
} state_t;


module display (
  input  logic hzX,            // Prescaled clock for flashing alarm LED
  input  logic [3:0] state,     // Current state provided by the FSM
  output logic [63:0] ss,       // Combined eight seven-segment display outputs
  output logic red,
  output logic green,
  output logic blue
);

  // --------------------------------------------------------------------------
  // Security Status Display Logic
  // --------------------------------------------------------------------------
  // Assigns the seven-segment character patterns and LED outputs based
  // on the current FSM state. Each eight-bit section of ss corresponds
  // to an individual seven-segment display, including its decimal point.

  always_comb begin
      case (state)

          // Locked state: Display "SECURE" and enable the blue LED.
          LS0, LS1, LS2, LS3, LS4, LS5, LS6, LS7: begin
              ss = 64'b01101101_01111001_00111001_00111110_01010000_01111001;

              // Enable the decimal point corresponding to the current
              // verification stage. The decimal point moves from left
              // to right as correct combination bits are entered.
              ss[(7 - state)*8 + 7] = 1'b1;

              red = 1'b0;
              green = 1'b0;
              blue = 1'b1;
          end

          // Initialization state: Keep the displays and status LEDs
          // disabled while the user programs the combination.
          INIT: begin
              ss = 64'b0;
              red = 1'b0;
              green = 1'b0;
              blue = 1'b0;
          end

          // Unlocked state: Display "OPEN" and enable the green LED
          // after all eight combination bits are entered correctly.
          OPEN: begin
              ss = 64'b00111111_01110011_01111001_01010100;
              red = 1'b0;
              green = 1'b1;
              blue = 1'b0;
          end

          // Alarm state: Display "CALL 911" and flash the red LED
          // at the frequency of the prescaled clock.
          ALARM: begin
              ss = 64'b00111001_01110111_00111000_00111000_00000000_01100111_00000110_00000110;
              red = hzX;
              green = 1'b0;
              blue = 1'b0;
          end

          // Disable all display outputs and LEDs for undefined states.
          // Ensures that all outputs are assigned for every state.
          default: begin
              ss = 64'b0;
              red = 1'b0;
              green = 1'b0;
              blue = 1'b0;
          end

      endcase
  end

endmodule