module sequence_sr(input logic clk, input logic rst, input logic en, input logic button, output logic [7:0] seq);

  logic [7:0] next_seq;
  
  always_ff @(posedge clk or posedge rst) begin
    if(rst) begin
      seq <= 8'b0;
    end
    else begin
      seq <= next_seq; 
    end
  end
  
  always_comb begin
    next_seq = seq;
    if(en) begin
      if(button) begin
        next_seq = {seq[6:0], 1'b1};
      end
      else begin
        next_seq = {seq[6:0], 1'b0};
      end
    end
  end
endmodule