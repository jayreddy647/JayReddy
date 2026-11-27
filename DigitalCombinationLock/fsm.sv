// ============================================================================
// Module: fsm
// Description:
//   Finite state machine for the digital combination lock. Verifies the
//   entered binary sequence by comparing each button input against the
//   corresponding bit of the stored combination.
//
//   Advances through eight verification states when the entered bits are
//   correct. An incorrect entry triggers the alarm state, while eight
//   consecutive correct entries unlock the system. The alarm state is
//   maintained until a system reset occurs.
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


module fsm (
  input logic clk,
  input logic rst,
  input logic [4:0] keyout,    // Encoded push-button input
  input logic [7:0] seq,       // Stored eight-bit combination
  output logic [3:0] state
);

  state_t lockstate, n_lockstate;  // Current and next FSM states

  logic M;                        // Match with the expected combination bit
  logic R;                        // Restart or relock signal


  // --------------------------------------------------------------------------
  // State Register
  // --------------------------------------------------------------------------
  // Initializes the FSM to INIT on an active-high asynchronous reset.
  // Otherwise, stores the next calculated state on the rising edge of clk.

  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      lockstate <= INIT;
    end
    else begin
      lockstate <= n_lockstate;
    end
  end

  // Provide the current state to the external display and control logic.
  assign state = lockstate;


  // --------------------------------------------------------------------------
  // Combination Verification
  // --------------------------------------------------------------------------
  // Inverts the lower three bits of lockstate to determine which bit
  // of the stored sequence should be compared against the button input.
  // LS0 corresponds to seq[7], while LS7 corresponds to seq[0].

  assign M = (keyout[0] == seq[~lockstate[2:0]]) ? 1'b1 : 1'b0;

  // Button 16 begins or restarts combination verification.
  assign R = (keyout == 5'd16) ? 1'b1 : 1'b0;


  // --------------------------------------------------------------------------
  // Next State Logic
  // --------------------------------------------------------------------------
  // Determines the next state using the current lock state, match
  // signal, and restart signal. The casez statement allows wildcard
  // comparisons when the match signal does not affect a transition.

  always_comb begin
    casez ({lockstate, M, R})

        // Exit initialization and begin combination verification
        // when the restart button is pressed.
        {INIT, 1'b?, 1'b1}: n_lockstate = LS0;

        // Advance to the next verification state when the entered
        // bit matches the corresponding stored bit.
        {LS0, 1'b1, 1'b0}: n_lockstate = LS1;
        {LS1, 1'b1, 1'b0}: n_lockstate = LS2;
        {LS2, 1'b1, 1'b0}: n_lockstate = LS3;
        {LS3, 1'b1, 1'b0}: n_lockstate = LS4;
        {LS4, 1'b1, 1'b0}: n_lockstate = LS5;
        {LS5, 1'b1, 1'b0}: n_lockstate = LS6;
        {LS6, 1'b1, 1'b0}: n_lockstate = LS7;

        // Unlock the system after the eighth correct entry.
        {LS7, 1'b1, 1'b0}: n_lockstate = OPEN;

        // Relock the system without modifying the stored combination.
        {OPEN, 1'b?, 1'b1}: n_lockstate = LS0;

        // Trigger the alarm if an incorrect bit is entered at any
        // stage of combination verification.
        {LS0, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS1, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS2, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS3, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS4, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS5, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS6, 1'b0, 1'b0}: n_lockstate = ALARM;
        {LS7, 1'b0, 1'b0}: n_lockstate = ALARM;

        // Restart verification from LS0 when the restart button
        // is pressed, regardless of whether the entered bit matches.
        {LS1, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS2, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS3, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS4, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS5, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS6, 1'b?, 1'b1}: n_lockstate = LS0;
        {LS7, 1'b?, 1'b1}: n_lockstate = LS0;

        // Retain the current state when no transition applies.
        // This also maintains the ALARM state until a system reset.
        default: n_lockstate = lockstate;

    endcase
  end

endmodule