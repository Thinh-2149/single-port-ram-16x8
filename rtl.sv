module circuit(input wire clk, write_enable, input wire [3:0] address,
               input wire [7:0] write_data, output reg [7:0] read_data);
  reg [7:0] memory [0:15];
  always @(posedge clk) begin
    if (write_enable) memory[address] <= write_data;
    else read_data <= memory[address];
  end
endmodule
