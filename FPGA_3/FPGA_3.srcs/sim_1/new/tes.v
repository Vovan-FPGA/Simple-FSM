`timescale 1ns / 1ps


module tes();

reg clk = 0;

always #10 clk = ~clk;

reg b;

reg [4:0]SW;

wire [6:0]SEG;
wire [7:0]AN;

initial begin 

#100
SW = 0;
b = 0;
#100
b = 1;
#100
b = 0;
#100
b = 1;
#100
b = 0;
#100
b = 1;
#100
b = 0;
#100
b = 1;
#100
b = 0;
#100
b = 1;
#100
b = 0;
#100
b = 1;
#100
b = 0;
#100
SW = 5'b11001;
#100
b = 1;
#100
b = 0;
#100
b = 1;
#100
b = 0;
#100
b = 1;
#100
b = 0;
#100
b = 1;
#100
b = 0;
SW = 5'b11111;
#100
b = 1;
#100
b = 0;
#100
b = 1;
#100
b = 0;


end


top topq(
    .CLK100MHZ(clk),
    .CPU_RESETN(1),
    .SW(SW),
    .BTNC(b),
    .SEG(SEG),
    .AN(AN)
    );

endmodule
