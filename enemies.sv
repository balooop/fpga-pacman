//-------------------------------------------------------------------------
//	enemacter_movement.sv
//	Eshan Dhar & Pavan Balo
//	Spring 2021	
//             
//	Modified from Enem.sv                                               --
//  Viral Mehta                                                        --
//  Spring 2005                                                        --
//                                                                       --
//  Modified by Stephen Kempf 03-01-2006                               --
//                              03-12-2007                               --
//  Translated by Joe Meng    07-07-2013                               --
//  Fall 2014 Distribution                                             --
//                                                                       --
//  For use with ECE 298 Lab 7                                         --
//  UIUC ECE Department                                                --
//-------------------------------------------------------------------------
// @ADD wall detection, remove bounce, coin detection
// @MODIFY use single enemy module instead of 3, pass in step size to make some slower and some faster



module  Enemy ( 	input Reset, frame_clk,  
						input [1:0] numSeconds, 
						input [3:0] Sec_l,
                  input [9:0] Start_X_Motion, Start_Y_Motion, Enem_X_Center, Enem_Y_Center, PacX, PacY,
						input [7:0] keycode,
						input [4:0] randNum,
               	output [9:0]  EnemX, EnemY,
						output [3:0] testOut
						);
    
	logic [9:0] Enem_X_Pos, Enem_X_Motion, Enem_Y_Pos, Enem_Y_Motion, Enem_Size, Enem_X_Offset, Enem_Y_Offset;
	logic [1:0] curCase;

	parameter [9:0] Enem_X_Min=0;       // Leftmost point on the X axis
	parameter [9:0] Enem_X_Max=639;     // Rightmost point on the X axis
	parameter [9:0] Enem_Y_Min=0;       // Topmost point on the Y axis
	parameter [9:0] Enem_Y_Max=479;     // Bottommost point on the Y axis
	parameter [9:0] Enem_X_Step=2;      // Step size on the X axis
	parameter [9:0] Enem_Y_Step=2;      // Step size on the Y axis
	parameter screen_width = 160;
	parameter screen_height = 120;
	parameter shift = 2;
	parameter enemSpeed = 2'd2;
	 
	logic isWall, moveFlag;
	logic Walls[(screen_width *screen_height)-1:0];
	 
	initial begin  
		  $readmemb("graphics/maze.txt", Walls);
	end
	
	assign isWall = Walls[((Enem_X_Pos + Enem_X_Offset) >> 2) + (((Enem_Y_Pos + Enem_Y_Offset) >> 2) * 160)];
	// helper variables for corner based hit detection
	logic enemTRR, enemTRT, enemTLL, enemTLT, enemBRR, enemBRB, enemBLL, enemBLB, enemLC, enemTC, enemRC, enemBC;
	logic enemTop, EnemBottom, EnemLeft, EnemRight;
	logic [1:0] random_direction;
	assign testOut = {2'b0, curCase};
	always_comb 
		begin

			// use 10 as offset to roughly center enemies
			enemTRR = Walls[((Enem_X_Pos + Enem_Size) >> 2) + (((Enem_Y_Pos + 1) >> 2) * 160)]; // top right right (adjust Y down 1)
			enemBRR = Walls[((Enem_X_Pos + Enem_Size) >> 2) + (((Enem_Y_Pos + Enem_Size - 2)  >> 2) * 160)]; // bottom right right (adjust Y up 1)
			enemTRT = Walls[((Enem_X_Pos + Enem_Size - 2) >> 2) + (((Enem_Y_Pos - 1) >> 2) * 160)]; // top right right (adjust X left 1)
			enemTLT = Walls[((Enem_X_Pos + 1) >> 2) + (((Enem_Y_Pos - 1) >> 2) * 160)]; // top left top (adjust X right 1)
			enemTLL = Walls[((Enem_X_Pos - 1) >> 2) + (((Enem_Y_Pos + 1)  >> 2) * 160)]; // top left left (adjust Y down 1 1)
			enemBLL = Walls[((Enem_X_Pos - 1) >> 2) + (((Enem_Y_Pos + Enem_Size - 2)  >> 2) * 160)]; // bottom left left (adjust Y up 1)
			enemBRB = Walls[((Enem_X_Pos + Enem_Size - 2) >> 2) + (((Enem_Y_Pos + Enem_Size)  >> 2) * 160)]; // bottom right bottom (adjust X left 1)
			enemBLB = Walls[((Enem_X_Pos + 1) >> 2) + (((Enem_Y_Pos + Enem_Size)  >> 2) * 160)]; // bottom right bottom (adjust X right 1)
				
		end
	assign Enem_Size = 16;  // assigns the value 4 as a 10-digit binary number, ie "0000000100"
   always_ff @ (posedge Reset or posedge frame_clk )
   begin: Move_Enem
		if (Reset)  // Asynchronous Reset
			begin 
				Enem_X_Motion <= Start_X_Motion; //Enem_Y_Step;
				Enem_Y_Motion <= Start_Y_Motion; //Enem_X_Step;
				Enem_X_Offset <= 9'd0; 
				Enem_Y_Offset <= 9'd0; 
				Enem_Y_Pos <= Enem_Y_Center;
				Enem_X_Pos <= Enem_X_Center;
			end
           
		else
			begin 

			if (enemBLB || enemBRB)  // Enem is at the bottom edge, BOUNCE!
				begin
					Enem_Y_Motion <= 10'b0;  // 2's complement.
				end
			if (enemTLT || enemTRT)  // Enem is at the top edge, BOUNCE!
				begin
					Enem_Y_Motion <= 10'b0;
				end
					
			if (enemTRR || enemBRR)  // Enem is at the Right edge, BOUNCE!
				begin
					Enem_X_Motion <= 10'b0;  // 2's complement.
				end
					
			if (enemTLL || enemBLL)  // Enem is at the Left edge, BOUNCE!
				begin
					Enem_X_Motion <= 10'b0;
				end	  

				/* MOVEMENT DETECTION W/ KEYCODES */
				if ((Sec_l % numSeconds) == 0 && moveFlag)
				begin
//					curCase <= (PacX + PacY - Sec_l) % 4;
					curCase <= randNum % 4;
					moveFlag <= 0;
					unique case (curCase)
						2'd0 : 
						begin
							if (((Enem_X_Pos - 1) >= Enem_X_Min) && !enemTLL && !enemBLL)
								begin
									Enem_X_Motion <= -1 * enemSpeed;//A
									Enem_Y_Motion<= 0;
									Enem_X_Offset <= 0;
								end
							else if (((Enem_X_Pos + Enem_Size) <= Enem_X_Max) && !enemTRR && !enemBRR)
								begin
									Enem_X_Motion <= enemSpeed;//D
									Enem_Y_Motion <= 0;
									Enem_X_Offset <= Enem_Size - 1;
								end
							else if (((Enem_Y_Pos + Enem_Size) <= Enem_Y_Max) && !enemBLB && !enemBRB)
								begin
									Enem_Y_Motion <= enemSpeed;//S
									Enem_X_Motion <= 0;
									Enem_Y_Offset <= Enem_Size - 1;
								end
							else if (((Enem_Y_Pos - 1) >= Enem_Y_Min) && !enemTLT && !enemTRT)
								begin
									Enem_Y_Motion <= -1 * enemSpeed;//W
									Enem_X_Motion <= 0;
									Enem_Y_Offset <= 0;
								end
						end
						2'd1 : 
						begin
							if (((Enem_X_Pos + Enem_Size) <= Enem_X_Max) && !enemTRR && !enemBRR)
								begin
									Enem_X_Motion <= enemSpeed;//D
									Enem_Y_Motion <= 0;
									Enem_X_Offset <= Enem_Size - 1;
								end
							else if (((Enem_Y_Pos + Enem_Size) <= Enem_Y_Max) && !enemBLB && !enemBRB)
								begin
									Enem_Y_Motion <= enemSpeed;//S
									Enem_X_Motion <= 0;
									Enem_Y_Offset <= Enem_Size - 1;
								end
							else if (((Enem_Y_Pos - 1) >= Enem_Y_Min) && !enemTLT && !enemTRT)
								begin
									Enem_Y_Motion <= -1 * enemSpeed;//W
									Enem_X_Motion <= 0;
									Enem_Y_Offset <= 0;
								end
							else if (((Enem_X_Pos - 1) >= Enem_X_Min) && !enemTLL && !enemBLL)
								begin
									Enem_X_Motion <= -1 * enemSpeed;//A
									Enem_Y_Motion<= 0;
									Enem_X_Offset <= 0;
								end
						end								
						2'd2 : 
						begin
							if (((Enem_Y_Pos + Enem_Size) <= Enem_Y_Max) && !enemBLB && !enemBRB)
								begin
									Enem_Y_Motion <= enemSpeed;//S
									Enem_X_Motion <= 0;
									Enem_Y_Offset <= Enem_Size - 1;
								end
							else if (((Enem_Y_Pos - 1) >= Enem_Y_Min) && !enemTLT && !enemTRT)
								begin
									Enem_Y_Motion <= -1 * enemSpeed;//W
									Enem_X_Motion <= 0;
									Enem_Y_Offset <= 0;
								end
							else if (((Enem_X_Pos - 1) >= Enem_X_Min) && !enemTLL && !enemBLL)
								begin
									Enem_X_Motion <= -1 * enemSpeed;//A
									Enem_Y_Motion<= 0;
									Enem_X_Offset <= 0;
								end
							else if (((Enem_X_Pos + Enem_Size) <= Enem_X_Max) && !enemTRR && !enemBRR)
								begin
									Enem_X_Motion <= enemSpeed;//D
									Enem_Y_Motion <= 0;
									Enem_X_Offset <= Enem_Size - 1;
								end
						end
								
						2'd3 : 
						begin
							if (((Enem_Y_Pos - 1) >= Enem_Y_Min) && !enemTLT && !enemTRT)
								begin
									Enem_Y_Motion <= -1 * enemSpeed;//W
									Enem_X_Motion <= 0;
									Enem_Y_Offset <= 0;
								end
							else if (((Enem_X_Pos - 1) >= Enem_X_Min) && !enemTLL && !enemBLL)
								begin
									Enem_X_Motion <= -1 * enemSpeed;//A
									Enem_Y_Motion<= 0;
									Enem_X_Offset <= 0;
								end
							else if (((Enem_X_Pos + Enem_Size) <= Enem_X_Max) && !enemTRR && !enemBRR)
								begin
									Enem_X_Motion <= enemSpeed;//D
									Enem_Y_Motion <= 0;
									Enem_X_Offset <= Enem_Size - 1;
								end
				 			else if (((Enem_Y_Pos + Enem_Size) <= Enem_Y_Max) && !enemBLB && !enemBRB)
								begin
									Enem_Y_Motion <= enemSpeed;//S
									Enem_X_Motion <= 0;
									Enem_Y_Offset <= Enem_Size - 1;
								end
							end	  
						
						default: ;
					endcase
				end
				else if ((Sec_l % numSeconds) != 0)
					begin
						moveFlag <= 1;
					end
				 
				 Enem_Y_Pos <= (Enem_Y_Pos + Enem_Y_Motion);  // Update Enem position
				 Enem_X_Pos <= (Enem_X_Pos + Enem_X_Motion);      
			
			end  
    end
       
    assign EnemX = Enem_X_Pos;
   
    assign EnemY = Enem_Y_Pos;

endmodule