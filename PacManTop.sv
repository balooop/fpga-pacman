//-------------------------------------------------------------------------
//                                                                       --
//                                                                       --
//      For use with ECE 385 Lab 62                                       --
//      UIUC ECE Department                                              --
//-------------------------------------------------------------------------


module PacManTop (

      ///////// Clocks /////////
      input     MAX10_CLK1_50, 

      ///////// KEY /////////
      input    [ 1: 0]   KEY,

      ///////// SW /////////
      input    [ 9: 0]   SW,

      ///////// LEDR /////////
      output   [ 9: 0]   LEDR,

      ///////// HEX /////////
      output   [ 7: 0]   HEX0,
      output   [ 7: 0]   HEX1,
      output   [ 7: 0]   HEX2,
      output   [ 7: 0]   HEX3,
      output   [ 7: 0]   HEX4,
      output   [ 7: 0]   HEX5,

      ///////// SDRAM /////////
      output             DRAM_CLK,
      output             DRAM_CKE,
      output   [12: 0]   DRAM_ADDR,
      output   [ 1: 0]   DRAM_BA,
      inout    [15: 0]   DRAM_DQ,
      output             DRAM_LDQM,
      output             DRAM_UDQM,
      output             DRAM_CS_N,
      output             DRAM_WE_N,
      output             DRAM_CAS_N,
      output             DRAM_RAS_N,

      ///////// VGA /////////
      output             VGA_HS,
      output             VGA_VS,
      output   [ 3: 0]   VGA_R,
      output   [ 3: 0]   VGA_G,
      output   [ 3: 0]   VGA_B,


      ///////// ARDUINO /////////
      inout    [15: 0]   ARDUINO_IO,
      inout              ARDUINO_RESET_N 

);
/*
BUGS:
- Hit detection not working well, might need to check isWall for each side of pacman
- Bit of a gap between pacman and some walls when you run into them
- If you hold down an arrow and run into a wall, you can sometimes get stuck inside the wall and cant get out
*/



logic Reset_h, vssig, blank, sync, VGA_Clk;


//=======================================================
//  REG/WIRE declarations
//=======================================================
	logic SPI0_CS_N, SPI0_SCLK, SPI0_MISO, SPI0_MOSI, USB_GPX, USB_IRQ, USB_RST, char_on;
	logic [3:0] hex_num_4, hex_num_3, hex_num_1, hex_num_0;//, randomNumber; //4 bit input hex digits
	logic [1:0] signs;
	logic [1:0] hundreds;
	logic [9:0] drawxsig, drawysig, charxsig, charysig, redxsig, redysig, bluexsig, blueysig, orangexsig, orangeysig, pinkxsig, pinkysig, charsizesig;
	logic [7:0] Red, Blue, Green; 
	logic [7:0] keycode;
	logic [25:0] time_counter;
	logic [3:0] Sec_l, Sec_h, Min, resetSig;
	logic [11:0] Points, testOut;
	logic endGame, EnemBlueReset, EnemOrangeReset, EnemPinkReset, EnemRedReset;
	logic	[4:0]	randomNumber;
//=======================================================
//  Structural coding
//=======================================================
	assign ARDUINO_IO[10] = SPI0_CS_N;
	assign ARDUINO_IO[13] = SPI0_SCLK;
	assign ARDUINO_IO[11] = SPI0_MOSI;
	assign ARDUINO_IO[12] = 1'bZ;
	assign SPI0_MISO = ARDUINO_IO[12];
	
	assign ARDUINO_IO[9] = 1'bZ; 
	assign USB_IRQ = ARDUINO_IO[9];
		
	//Assignments specific to Circuits At Home UHS_20
	assign ARDUINO_RESET_N = USB_RST;
	assign ARDUINO_IO[7] = USB_RST;//USB reset 
	assign ARDUINO_IO[8] = 1'bZ; //this is GPX (set to input)
	assign USB_GPX = 1'b0;//GPX is not needed for standard USB host - set to 0 to prevent interrupt
	
	//Assign uSD CS to '1' to prevent uSD card from interfering with USB Host (if uSD card is plugged in)
	assign ARDUINO_IO[6] = 1'b1;
	
	//Assign one button to reset
	assign {Reset_h}=~ (KEY[0]);

	//Our A/D converter is only 12 bit
	assign VGA_R = Red[7:4];
	assign VGA_B = Blue[7:4];
	assign VGA_G = Green[7:4];
	
	pacman_soc u0 (
		.clk_clk                           (MAX10_CLK1_50),  //clk.clk
		.reset_reset_n                     (1'b1),           //reset.reset_n
//		.altpll_0_locked_conduit_export    (1'b1),               //altpll_0_locked_conduit.export
//		.altpll_0_phasedone_conduit_export (1'b1),               //altpll_0_phasedone_conduit.export
//		.altpll_0_areset_conduit_export    (1'b1),               //altpll_0_areset_conduit.export
		.key_external_connection_export    (KEY),            //key_external_connection.export

		//SDRAM
		.sdram_clk_clk(DRAM_CLK),                            //clk_sdram.clk
		.sdram_wire_addr(DRAM_ADDR),                         //sdram_wire.addr
		.sdram_wire_ba(DRAM_BA),                             //.ba
		.sdram_wire_cas_n(DRAM_CAS_N),                       //.cas_n
		.sdram_wire_cke(DRAM_CKE),                           //.cke
		.sdram_wire_cs_n(DRAM_CS_N),                         //.cs_n
		.sdram_wire_dq(DRAM_DQ),                             //.dq
		.sdram_wire_dqm({DRAM_UDQM,DRAM_LDQM}),              //.dqm
		.sdram_wire_ras_n(DRAM_RAS_N),                       //.ras_n
		.sdram_wire_we_n(DRAM_WE_N),                         //.we_n

		//USB SPI	
		.spi0_SS_n(SPI0_CS_N),
		.spi0_MOSI(SPI0_MOSI),
		.spi0_MISO(SPI0_MISO),
		.spi0_SCLK(SPI0_SCLK),
		
		//USB GPIO
		.usb_rst_export(USB_RST),
		.usb_irq_export(USB_IRQ),
		.usb_gpx_export(USB_GPX),
		
		//LEDs and HEX
		.hex_digits_export({hex_num_4, hex_num_3, hex_num_1, hex_num_0}),
		.leds_export({hundreds, signs, LEDR}),
		.keycode_export(keycode)
		
	 );


	//instantiate a vga_controller, char, and color_mapper here with the ports.
  vga_controller myvga( 	.Clk(MAX10_CLK1_50),       	// 50 MHz clock
									.Reset(Reset_h || endGame),     					// reset signal
									.hs(VGA_HS),        						// Horizontal sync pulse.  Active low
									.vs(VGA_VS),        						// Vertical sync pulse.  Active low
									.pixel_clk(VGA_Clk), 					// 25 MHz pixel clock output
									.blank(blank),     						// Blanking interval indicator.  Active low.
									.sync(sync),      						// Composite Sync signal.  Active low.  We don't use it in this lab, but the video DAC on the DE2 board requires an input for it.
									.DrawX(drawxsig),     					// horizontal coordinate
									.DrawY(drawysig) );   					// vertical coordinate
							
							
	Character	pac_man(	.Reset(Reset_h || endGame),		// maybe?? @ASK
							.frame_clk(VGA_VS),
							.keycode(keycode),
							.CharX(charxsig),
							.CharY(charysig),
							.CharS(charsizesig)
					);	
	Enemy	blueEnem(	.Reset(Reset_h || endGame || EnemBlueReset),		// maybe?? @ASK
							.frame_clk(VGA_VS),
							.Start_X_Motion(0), .Start_Y_Motion(0), .Enem_X_Center(10'd40), .Enem_Y_Center(10'd40),
							.keycode(keycode),
							.EnemX(bluexsig),
							.EnemY(blueysig),
							.Sec_l(Sec_l),
							.testOut(testOut),
							.PacX(charxsig),
							.PacY(charysig),
							.numSeconds(1),
							.randNum(randomNumber)
					);	
					
	Enemy	orangeEnem(	.Reset(Reset_h || endGame || EnemOrangeReset),		// maybe?? @ASK
							.frame_clk(VGA_VS),
							.Start_X_Motion(0), .Start_Y_Motion(0), .Enem_X_Center(10'd583), .Enem_Y_Center(10'd40),
							.keycode(keycode),
							.EnemX(orangexsig),
							.EnemY(orangeysig),
							.Sec_l(Sec_l),
							.PacX(charxsig),
							.PacY(charysig),
							.numSeconds(2),
							.randNum(randomNumber)
					);	
					
	Enemy	pinkEnem(	.Reset(Reset_h || endGame || EnemPinkReset),		// maybe?? @ASK
							.frame_clk(VGA_VS),
							.Start_X_Motion(0), .Start_Y_Motion(0), .Enem_X_Center(10'd40), .Enem_Y_Center(10'd423),
							.keycode(keycode),
							.EnemX(pinkxsig),
							.EnemY(pinkysig),
							.Sec_l(Sec_l),
							.PacX(charxsig),
							.PacY(charysig),
							.numSeconds(2),
							.randNum(randomNumber)
					);
					
	Enemy	redEnem(	.Reset(Reset_h || endGame || EnemRedReset),		// maybe?? @ASK
							.frame_clk(VGA_VS),
							.Start_X_Motion(0), .Start_Y_Motion(0), .Enem_X_Center(10'd583), .Enem_Y_Center(10'd423),
							.keycode(keycode),
							.EnemX(redxsig),
							.EnemY(redysig),
							.Sec_l(Sec_l),
							.PacX(charxsig),
							.PacY(charysig),
							.numSeconds(2),
							.randNum(randomNumber)
					);

	fibonacci_lfsr		randomNum( .clk(MAX10_CLK1_50), .rst(Reset_h), .data(randomNumber));

	color_mapper mycolormapper(	.CharX(charxsig),
											.CharY(charysig),
											.DrawX(drawxsig),
											.DrawY(drawysig),
											.Char_size(charsizesig),
											.Red(Red),
											.Green(Green),
											.Blue(Blue),
											.Clk(MAX10_CLK1_50),
											.Reset(Reset_h || endGame),
											.blank(blank),
											.Points(Points),
											.EnemBlueX(bluexsig), 
											.EnemBlueY(blueysig), 
											.EnemOrangeX(orangexsig), 
											.EnemOrangeY(orangeysig), 
											.EnemPinkX(pinkxsig), 
											.EnemPinkY(pinkysig), 
											.EnemRedX(redxsig), 
											.EnemRedY(redysig),
											.endGame(endGame),
											.EnemBlueReset(EnemBlueReset), 
											.EnemOrangeReset(EnemOrangeReset), 
											.EnemPinkReset(EnemPinkReset), 
											.EnemRedReset(EnemRedReset),
											.keycode(keycode)
											);

	gametimer	timer1(	.Clk(MAX10_CLK1_50),
								.counter_in(time_counter),
								.Sec_l_in(Sec_l),
								.Sec_h_in(Sec_h),
								.Min_in(Min),
								.Min_out(Min),
								.Sec_l_out(Sec_l),
								.Sec_h_out(Sec_h),							
								.counter_out(time_counter),
								.Reset(Reset_h)
							);

	HexDriver hex_driver0(Points[3:0], HEX0);
	HexDriver hex_driver1(Points[7:4], HEX1);
	HexDriver hex_driver2(Points[11:8], HEX2);
	HexDriver hex_driver3(Sec_l, HEX3);
	HexDriver hex_driver4(Sec_h, HEX4);
	HexDriver hex_driver5(randomNumber[3:0], HEX5);
							
endmodule 