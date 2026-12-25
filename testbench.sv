module testbench();

timeunit 10ns;			// Half clock cycle at 50 MHz

timeprecision 1ns;
	
	logic MAX10_CLK1_50;
	logic [1:0] KEY;
	logic [9:0] SW;

	

	always begin : CLOCK_GENERATION	
		#1 MAX10_CLK1_50 = ~MAX10_CLK1_50;		// toggle the clock
	end
	
	
	initial begin : CLOCK_INITIALIZATION
		MAX10_CLK1_50 = 0;		// initialize clock to value 0
	end
	
	PacManTop pacman(.MAX10_CLK1_50(MAX10_CLK1_50), .KEY(KEY), .SW(SW));
	
	initial begin : TEST_VECTORS
//    Reset = 1;
//	 #2;
//	 Reset = 0;
	end
	
endmodule
	