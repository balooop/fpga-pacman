//-------------------------------------------------------------------------
//	character_movement.sv
//	Eshan Dhar & Pavan Balo
//	Spring 2021	
//             
//	Modified from Char.sv                                               --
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



module  Character ( input Reset, frame_clk,
					input [7:0] keycode,
               		output [9:0]  CharX, CharY, CharS//							, LEDR 
					);
    
	logic [9:0] Char_X_Pos, Char_X_Motion, Char_Y_Pos, Char_Y_Motion, Char_Size, Char_X_Offset, Char_Y_Offset;
	 
	parameter [9:0] Char_X_Center=315;  // Center position on the X axis
	parameter [9:0] Char_Y_Center=288;  // Center position on the Y axis
	parameter [9:0] Char_X_Min=0;       // Leftmost point on the X axis
	parameter [9:0] Char_X_Max=639;     // Rightmost point on the X axis
	parameter [9:0] Char_Y_Min=0;       // Topmost point on the Y axis
	parameter [9:0] Char_Y_Max=479;     // Bottommost point on the Y axis
	parameter [9:0] Char_X_Step=2;      // Step size on the X axis
	parameter [9:0] Char_Y_Step=2;      // Step size on the Y axis
	parameter screen_width = 160;
	parameter screen_height = 120;
	parameter shift = 2;
	parameter enemSpeed = 2'd1;

	 
	logic isWall;
	logic Walls[(screen_width *screen_height)-1:0];
	 
	initial begin  
		  $readmemb("graphics/maze.txt", Walls);
	end
	
	assign isWall = Walls[((Char_X_Pos + Char_X_Offset) >> 2) + (((Char_Y_Pos + Char_Y_Offset) >> 2) * 160)];
	// helper variables for corner based hit detection
	logic charTRR, charTRT, charTLL, charTLT, charBRR, charBRB, charBLL, charBLB;
	logic charTop, CharBottom, CharLeft, CharRight;
	 
	// logic hitDetection;
	always_comb 
		begin
			// wall detection hitboxes - 2 per corner (1 for either possible direction of collision at that corner)
			charTRR = Walls[((Char_X_Pos + Char_Size) >> 2) + (((Char_Y_Pos + 1) >> 2) * 160)]; // top right right (adjust Y down 1)
			charBRR = Walls[((Char_X_Pos + Char_Size) >> 2) + (((Char_Y_Pos + Char_Size - 2)  >> 2) * 160)]; // bottom right right (adjust Y up 1)
			charTRT = Walls[((Char_X_Pos + Char_Size - 2) >> 2) + (((Char_Y_Pos - 1) >> 2) * 160)]; // top right right (adjust X left 1)
			charTLT = Walls[((Char_X_Pos + 1) >> 2) + (((Char_Y_Pos - 1) >> 2) * 160)]; // top left top (adjust X right 1)
			charTLL = Walls[((Char_X_Pos - 1) >> 2) + (((Char_Y_Pos + 1)  >> 2) * 160)]; // top left left (adjust Y down 1 1)
			charBLL = Walls[((Char_X_Pos - 1) >> 2) + (((Char_Y_Pos + Char_Size - 2)  >> 2) * 160)]; // bottom left left (adjust Y up 1)
			charBRB = Walls[((Char_X_Pos + Char_Size - 2) >> 2) + (((Char_Y_Pos + Char_Size)  >> 2) * 160)]; // bottom right bottom (adjust X left 1)
			charBLB = Walls[((Char_X_Pos + 1) >> 2) + (((Char_Y_Pos + Char_Size)  >> 2) * 160)]; // bottom right bottom (adjust X right 1)
		end
	 
	 
	assign Char_Size = 16;  // assigns the value 4 as a 10-digit binary number, ie "0000000100"
   always_ff @ (posedge Reset or posedge frame_clk )
   begin: Move_Char
		if (Reset)  // Asynchronous Reset
			begin 
				Char_Y_Motion <= 10'd0; //Char_Y_Step;
				Char_X_Motion <= 10'd0; //Char_X_Step;
				Char_X_Offset <= 9'd0; 
				Char_Y_Offset <= 9'd0; 
				Char_Y_Pos <= Char_Y_Center;
				Char_X_Pos <= Char_X_Center;
			end
           
		else
			begin 

				
				/* STOP AT WALLS */
				if (charBLB || charBRB)  // Char is at the bottom edge, BOUNCE!
					begin
						Char_Y_Motion <= 10'b0;  // 2's complement.
					end
				if (charTLT || charTRT)  // Char is at the top edge, BOUNCE!
					begin
						Char_Y_Motion <= 10'b0;
					end
					  
				if (charTRR || charBRR)  // Char is at the Right edge, BOUNCE!
					begin
						Char_X_Motion <= 10'b0;  // 2's complement.
					end
					  
				if (charTLL || charBLL)  // Char is at the Left edge, BOUNCE!
					begin
						Char_X_Motion <= 10'b0;
					end	  
				
				/* MOVEMENT DETECTION W/ KEYCODES */
				case (keycode)
					8'h04 : 
					begin
			 			if (((Char_X_Pos - Char_Size) > Char_X_Min) && ((Char_X_Pos - Char_Size) > Char_X_Min) && !charTLL && !charBLL)
							begin
			 					Char_X_Motion <= -1 * enemSpeed;//A
			 					Char_Y_Motion<= 0;
								Char_X_Offset <= 0;
			 				end
			 		end
				        
			 		8'h07 : 
					begin
			 			if (((Char_X_Pos + Char_Size) < Char_X_Max) && ((Char_X_Pos + Char_Size) < Char_X_Max) && !charTRR && !charBRR)
							begin
			 					Char_X_Motion <= enemSpeed;//D
								Char_Y_Motion <= 0;
								Char_X_Offset <= Char_Size;
			 				end
			 			end
							  
			 		8'h16 : 
					begin
						if (((Char_Y_Pos + Char_Size) < Char_Y_Max) && ((Char_Y_Pos + Char_Size) < Char_Y_Max) && !charBLB && !charBRB)
							begin
								Char_Y_Motion <= enemSpeed;//S
			 					Char_X_Motion <= 0;
								Char_Y_Offset <= Char_Size;
			 				end
					end
							  
			 		8'h1A : 
					begin
			 			if (((Char_Y_Pos - Char_Size) > Char_Y_Min) && ((Char_Y_Pos - Char_Size) > Char_Y_Min) && !charTLT && !charTRT)
							begin
								Char_Y_Motion <= -1 * enemSpeed;//W
								Char_X_Motion <= 0;
								Char_Y_Offset <= 0;
							end
			 			end	  
			 		
					default: ;
			    endcase
				 
				 Char_Y_Pos <= (Char_Y_Pos + Char_Y_Motion);  // Update Char position
				 Char_X_Pos <= (Char_X_Pos + Char_X_Motion);
						
			end  
    end
       
    assign CharX = Char_X_Pos;
   
    assign CharY = Char_Y_Pos;
   
    assign CharS = Char_Size;
    

endmodule
