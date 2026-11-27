module fa(input logic a, input logic b, input logic ci, output logic s, output logic co);

  assign s = a ^ b ^ ci;
  assign co = a & b | a & ci | b & ci;

endmodule

module fa4(input logic [3:0]a, input logic[3:0]b, input logic ci, output logic [3:0]s, output logic co);

  logic c1;
  logic c2;
  logic c3;
  
  fa f1 (.a(a[0]), .b(b[0]), .ci(ci), .s(s[0]), .co(c1));
  fa f2 (.a(a[1]), .b(b[1]), .ci(c1), .s(s[1]), .co(c2));
  fa f3 (.a(a[2]), .b(b[2]), .ci(c2), .s(s[2]), .co(c3));
  fa f4 (.a(a[3]), .b(b[3]), .ci(c3), .s(s[3]), .co(co));
endmodule

module bcdadd1(input logic [3:0]a, input logic [3:0]b, input logic ci, output logic [3:0]s, output logic co);

  logic c1;
  logic Z;
  logic [3:0] temp_sum;
  logic dummy_co;

  fa4 f1 (.a(a), .b(b), .ci(ci), .s(temp_sum), .co(c1));
  
  assign Z = c1 | (temp_sum[3] & temp_sum[2]) | (temp_sum[3] & temp_sum[1]);
  
  fa4 f2 (.a(temp_sum), .b({1'b0, Z, Z, 1'b0}), .ci(1'b0), .s(s), .co(dummy_co));

  assign co = Z;

endmodule

module bcdadd4(input  logic [15:0] a, input logic [15:0] b, input logic ci, output logic [15:0] s, output logic co);

    logic c1, c2, c3;

    bcdadd1 d0 (.a(a[3:0]), .b(b[3:0]), .ci(ci), .s(s[3:0]), .co(c1));
    bcdadd1 d1 (.a(a[7:4]), .b(b[7:4]), .ci(c1), .s(s[7:4]), .co(c2));
    bcdadd1 d2 (.a(a[11:8]), .b(b[11:8]), .ci(c2), .s(s[11:8]), .co(c3));
    bcdadd1 d3 (.a(a[15:12]), .b(b[15:12]), .ci(c3), .s(s[15:12]), .co(co));

endmodule

module bcd9comp1(input logic [3:0]in, output logic [3:0]out);
  always_comb begin
    case(in)
      4'b0000: out = 4'b1001;
      4'b0001: out = 4'b1000;
      4'b0010: out = 4'b0111;
      4'b0011: out = 4'b0110;
      4'b0100: out = 4'b0101;
      4'b0101: out = 4'b0100;
      4'b0110: out = 4'b0011;
      4'b0111: out = 4'b0010;
      4'b1000: out = 4'b0001;
      4'b1001: out = 4'b0000;
      default: out = 4'b0000;
    endcase
  end
endmodule

module bcdaddsub4(input logic [15:0]a, input logic[15:0]b, input logic op, output logic [15:0]s);

  logic [15:0] b9;
  logic [15:0] bchosen;
  logic c1;
  logic c2;
  logic c3;
  logic c4;
  
  bcd9comp1 b0(.in(b[3:0]), .out(b9[3:0]));
  bcd9comp1 b1(.in(b[7:4]), .out(b9[7:4]));
  bcd9comp1 b2(.in(b[11:8]), .out(b9[11:8]));
  bcd9comp1 b3(.in(b[15:12]), .out(b9[15:12]));

  assign bchosen = op ? b9:b;
  
  bcdadd1 d0(.a(a[3:0]), .b(bchosen[3:0]), .ci(op), .s(s[3:0]), .co(c1));
  bcdadd1 d1(.a(a[7:4]), .b(bchosen[7:4]), .ci(c1), .s(s[7:4]), .co(c2));
  bcdadd1 d2(.a(a[11:8]), .b(bchosen[11:8]), .ci(c2), .s(s[11:8]), .co(c3));
  bcdadd1 d3(.a(a[15:12]), .b(bchosen[15:12]), .ci(c3), .s(s[15:12]), .co(c4));
  
endmodule