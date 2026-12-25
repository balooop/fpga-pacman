// 5-bit LFSR: https://stackoverflow.com/questions/14497877/how-to-implement-a-pseudo-hardware-random-number-generator
module fibonacci_lfsr(
	input clk,
	input rst,
	
	output logic [4:0] data
);

	logic [4:0] data_next;
	
	// @* = operate whenever anything in the block changes
	always @* begin
		data_next[4] = data[4] ^ data[1];
		data_next[3] = data[3] ^ data[0];
		data_next[2] = data[2] ^ data_next[4];
		data_next[1] = data[1] ^ data_next[3];
		data_next[0] = data[0] ^ data_next[2];
	end
	
	always_ff @(posedge clk or posedge rst)
		begin
			if (rst)
				data <= 5'h1f;
			else
				data <= data_next;
		end
endmodule