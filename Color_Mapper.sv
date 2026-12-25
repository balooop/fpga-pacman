//-------------------------------------------------------------------------
//    Color_Mapper.sv                                                    --
//    Stephen Kempf                                                      --
//    3-1-06                                                             --
//                                                                       --
//    Modified by David Kesler  07-16-2008                               --
//    Translated by Joe Meng    07-07-2013                               --
//                                                                       --
//    Fall 2014 Distribution                                             --
//                                                                       --
//    For use with ECE 385 Lab 7                                         --
//    University of Illinois ECE Department                              --
//-------------------------------------------------------------------------


module  color_mapper ( 	input 				  Reset, Clk, blank,
								input        [9:0] CharX, CharY, DrawX, DrawY, Char_size, EnemBlueX, EnemBlueY, EnemOrangeX, EnemOrangeY, EnemPinkX, EnemPinkY, EnemRedX, EnemRedY, 
								input [7:0] keycode,
								output logic [7:0]  Red, Green, Blue, 
								output logic [11:0] Points,
								output logic endGame, EnemBlueReset, EnemOrangeReset, EnemPinkReset, EnemRedReset,
								output logic [3:0] resetSig
								);

	// maze is 160x120 (scaled 640x480)
   	logic Char_on, Wall_on, Powerup_on;
	logic [1:0] Coin_on;
	logic [4:0] EnemBlueOn, EnemOrangeOn, EnemPinkOn, EnemRedOn;
   	parameter screen_width = 160;
   	parameter screen_height = 120;
   	parameter shift = 2;
	parameter maxPoints = 8'h214;
	logic pac [255:0];
	logic [3:0] enemy [255:0];
   	logic Walls[(screen_width *screen_height)-1:0];
	logic [1:0] Coins[(screen_width *screen_height)-1:0];
	logic [7:0] prev_key;

assign resetSig = {2'b0, endGame, Reset};
		
	always_ff @(posedge Clk)
	begin
		if (Reset)
		// read in arrays for various graphical elements
		begin
			$readmemh("graphics/enemy.txt", enemy);
			$readmemb("graphics/pacman.txt", pac);
			$readmemb("graphics/maze.txt", Walls);
			$readmemh("graphics/coins.txt", Coins);
			Points <= 0;
			Powerup_on <= 1'b0;
		end

		// deactivate powerup 
		if (Sec_h == 4'h1)
		begin
			Powerup_on <= 0;
		end

		// coin collection
		if (Char_on && Coins[((DrawX) >> 2) + (((DrawY) >> 2) * 160)]) // @TODO add powerup logic here
				begin
					// powerups are different collor
					if (Coins[((DrawX) >> 2) + (((DrawY) >> 2) * 160)] == 2)
						begin
							Powerup_on <= 1'b0;
							Powerup_on <= 1'b1;
						end
					// delete coin
					Coins[((DrawX) >> 2) + (((DrawY) >> 2) * 160)] <= 0;
					// increment points (in decimal)
					Points <= Points + 1;
					if (Points[3:0] == 4'h9)
						begin
							Points <= Points + 12'h07;
						end
					if (Points[7:4] == 4'h9 && Points[3:0] == 4'h9)
						begin
							Points <= Points + 12'h077;
						end
				end	
	end
	
	// initial read of coins array
	initial begin  
		$readmemh("graphics/coins.txt", Coins);
	end

   	int DistX, DistY, Size, EnemBlueDistX, EnemBlueDistY, EnemOrangeDistX, EnemOrangeDistY, EnemPinkDistX, EnemPinkDistY, EnemRedDistX, EnemRedDistY;
   	assign DistX = DrawX - CharX;
   	assign DistY = DrawY - CharY;

	assign EnemBlueDistX = DrawX - EnemBlueX;
   	assign EnemBlueDistY = DrawY - EnemBlueY;

	assign EnemOrangeDistX = DrawX - EnemOrangeX;
   	assign EnemOrangeDistY = DrawY - EnemOrangeY;

	assign EnemPinkDistX = DrawX - EnemPinkX;
   	assign EnemPinkDistY = DrawY - EnemPinkY;

	assign EnemRedDistX = DrawX - EnemRedX;
	assign EnemRedDistY = DrawY - EnemRedY;

	assign Size = Char_size;
	
    always_comb 
    begin:Char_on_proc
			Char_on = 1'b0;
			prev_key = 8'h0;
			EnemBlueOn = 5'b0;
			EnemOrangeOn = 5'b0;
			EnemPinkOn = 5'b0;
			EnemRedOn = 5'b0;
			endGame = 1'b0;

			EnemBlueReset = 1'b0;
			EnemOrangeReset = 1'b0;
			EnemPinkReset = 1'b0;
			EnemRedReset = 1'b0;
			Wall_on = Walls[(DrawX >> 2) + ((DrawY >> 2) * 160)];

			// drawing pacman
			if ( DistX < 16 && DistY < 16 && DistX >= 0 && DistY >= 0)
				begin	
					// implementation for flipping based on direction
					if (keycode == 8'h04 || keycode == 8'h07)
						begin
						prev_key = keycode;
							unique case(keycode)
								8'h04: // A (-x, y) (1, 2) = 33 -> (14,2) = 46
											// (2,1) = 18  -> (13, 1) = 29
									Char_on = pac[(15 - DistX) + 16*(DistY)];
								8'h07: //D (x, y) (1,2) = 33
									Char_on = pac[(DistX) + 16*(DistY)];
								default:
									Char_on = pac[(DistX) + 16*(DistY)];
							endcase
						end
					else
						begin
							unique case(prev_key)
								8'h04: // A (-x, y) (1, 2) = 33 -> (14,2) = 46
											// (2,1) = 18  -> (13, 1) = 29
									Char_on = pac[(15 - DistX) + 16*(DistY)];
								8'h07: //D (x, y) (1,2) = 33
									Char_on = pac[(DistX) + 16*(DistY)];
								default:
									Char_on = pac[(DistX) + 16*(DistY)];
							endcase
						end
				end
			
			// determines if enemies are present
			if ( EnemBlueDistX < 16 && EnemBlueDistY < 16 && EnemBlueDistX >= 0 && EnemBlueDistY >= 0)
				begin	
					EnemBlueOn = enemy[(EnemBlueDistX) + 16*(EnemBlueDistY)];
				end

			if ( EnemOrangeDistX < 16 && EnemOrangeDistY < 16 && EnemOrangeDistX >= 0 && EnemOrangeDistY >= 0)
				begin	
					EnemOrangeOn = enemy[(EnemOrangeDistX) + 16*(EnemOrangeDistY)];
				end

			if ( EnemPinkDistX < 16 && EnemPinkDistY < 16 && EnemPinkDistX >= 0 && EnemPinkDistY >= 0)
				begin	
					EnemPinkOn = enemy[(EnemPinkDistX) + 16*(EnemPinkDistY)];
				end

			if ( EnemRedDistX < 16 && EnemRedDistY < 16 && EnemRedDistX >= 0 && EnemRedDistY >= 0)
				begin	
					EnemRedOn = enemy[(EnemRedDistX) + 16*(EnemRedDistY)];
				end
				
			// end game on collision w/ enemy + no power up
			if ((Char_on && (EnemBlueOn || EnemOrangeOn || EnemPinkOn || EnemRedOn) && !Powerup_on) || Points >= maxPoints)
			begin
				endGame = 1'b1;
			end
			// reset enemy if collision + powerup on
			if (Char_on && EnemBlueOn && Powerup_on)
			begin
				EnemBlueReset = 1'b1;
			end
			if (Char_on && EnemOrangeOn && Powerup_on)
			begin
				EnemOrangeReset = 1'b1;
			end
			if (Char_on && EnemPinkOn && Powerup_on)
			begin
				EnemPinkReset = 1'b1;
			end
			if (Char_on && EnemRedOn && Powerup_on)
			begin
				EnemRedReset = 1'b1;
			end
				
			Coin_on = Coins[(DrawX >> 2) + ((DrawY >> 2) * 160)];

     end 
       
    
    always_comb
    begin
		if(!blank)
			begin
				Red = 8'h00;
				Green = 8'h00;
				Blue = 8'h00;
			end
		// draw enemies
		else if (EnemBlueOn) // draw enemy
			begin
				if (EnemBlueOn == 1 && Powerup_on == 0)
				begin
						Red = 8'h00;
						Green = 8'hff;
						Blue = 8'hff;
				end
				else if (EnemBlueOn == 1 && Powerup_on)
				begin
						Red = 8'h21;
						Green = 8'h21;
						Blue = 8'hde;
				end
				else if (EnemBlueOn == 2)
					begin
						Red = 8'h01;
						Green = 8'h00;
						Blue = 8'hf1;
				end
				else
				begin
						Red = 8'hff;
						Green = 8'hff;
						Blue = 8'hff;
				end
			end
			
		else if (EnemOrangeOn) // draw enemy
			begin
				if (EnemOrangeOn == 1 && Powerup_on == 0)
				begin
					Red = 8'hff;
					Green = 8'hb8;
					Blue = 8'h52;
				end
				else if (EnemOrangeOn == 1 && Powerup_on)
				begin
						Red = 8'h21;
						Green = 8'h21;
						Blue = 8'hde;
				end
				else if (EnemOrangeOn == 2)
				begin
					Red = 8'h01;
					Green = 8'h00;
					Blue = 8'hf1;
				end
				else
				begin
					Red = 8'hff;
					Green = 8'hff;
					Blue = 8'hff;
				end
			end
			
		else if (EnemPinkOn) // draw enemy
			begin
				if (EnemPinkOn == 1 && Powerup_on == 0)
				begin
					Red = 8'hff;
					Green = 8'hb8;
					Blue = 8'hff;
				end
				else if (EnemPinkOn == 1 && Powerup_on)
				begin
						Red = 8'h21;
						Green = 8'h21;
						Blue = 8'hde;
				end
				else if (EnemPinkOn == 2)
				begin
					Red = 8'h01;
					Green = 8'h00;
					Blue = 8'hf1;
				end
				else
				begin
					Red = 8'hff;
					Green = 8'hff;
					Blue = 8'hff;
				end
			end

		else if (EnemRedOn) // draw enemy
			begin
				if (EnemRedOn == 1 && Powerup_on == 0)
				begin
					Red = 8'hff;
					Green = 8'h00;
					Blue = 8'h00;
				end
				else if (EnemRedOn == 1 && Powerup_on)
				begin
						Red = 8'h21;
						Green = 8'h21;
						Blue = 8'hde;
				end
				else if (EnemRedOn == 2)
				begin
					Red = 8'h01;
					Green = 8'h00;
					Blue = 8'hf1;
				end
				else
				begin
					Red = 8'hff;
					Green = 8'hff;
					Blue = 8'hff;
				end
			end

		else if ((Char_on == 1'b1)) // draw pacman
			begin 
				Red = 8'hff;
				Green = 8'hff;
				Blue = 8'h00;
			end       

		else if (Wall_on == 1'b1) // draw wall
		  begin 
				Red = 8'h00; 
				Green = 8'h00;
				Blue = 8'h8B;
		  end
		  
		else if (Coins[(DrawX >> 2) + ((DrawY >> 2) * 160)] == 1)  // draw coins
        begin
            Red = 8'hFF;
            Green = 8'hFF;
            Blue = 8'hFF;
        end
		else if (Coins[(DrawX >> 2) + ((DrawY >> 2) * 160)] == 2)  // draw coins
        begin
            Red = 8'h66;
            Green = 8'hFF;
            Blue = 8'h00;
        end
		else // draw the black background
			begin
				Red = 8'h00;
            Green = 8'h00;
            Blue = 8'h00;
			end
    end 

	logic [25:0] time_counter;
	logic [3:0] Sec_l, Sec_h, Min;

	// game timer
	gametimer	timer1(	.Clk(Clk),
								.counter_in(time_counter),
								.Sec_l_in(Sec_l),
								.Sec_h_in(Sec_h),
								.Min_in(Min),
								.Min_out(Min),
								.Sec_l_out(Sec_l),
								.Sec_h_out(Sec_h),							
								.counter_out(time_counter),
								.Reset(!Powerup_on)
							);
    
endmodule
