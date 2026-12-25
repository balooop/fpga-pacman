module gametimer(		input logic Clk, Reset, 
							input logic [25:0] counter_in,
							input logic [3:0] Sec_l_in,
							input logic [3:0] Sec_h_in,
							input logic [3:0] Min_in,
							output logic [3:0] Min_out,
							output logic [3:0] Sec_l_out,
							output logic [3:0] Sec_h_out,							
							output logic [25:0] counter_out
						);
	// clock-based timer in minutes and seconds
	always_ff @(posedge Clk)
		begin
			if (Reset)
			begin
				Min_out <= 4'b0;
				Sec_l_out <= 4'b0;
				Sec_h_out <= 4'b0;
				counter_out <= 26'b0;
			end
			
			else if (counter_in != 26'd50000000)
				counter_out <= counter_in + 1'd1;
				
			else
				begin
				
				//in = 59
				//out = 0
					if (Sec_l_in == 4'd9)
						begin
							Sec_l_out <= 0;
							Sec_h_out <= Sec_h_in + 1;
							if (Sec_h_out == 4'd6)						
								begin
									Sec_h_out <= 0;
									Min_out <= Min_in + 1;
								end 
						end
					else
						Sec_l_out <= Sec_l_in +1;
				
					if (Min_out == 4'd10)
						begin
							Sec_l_out <= 6'd0;
							Sec_h_out <= 6'd0;
							Min_out <= 4'd0;
							counter_out <= 26'd0;
						end
					counter_out <= 26'd0;
				end
				
		end
endmodule