`timescale 1ns / 1ps

module clk_div(
    input clk,
    output clk_div
    );
    reg [15:0] c;
    reg clk_div_reg;
    
    initial begin 
        c = 0;
        clk_div_reg = 0;
        end
        
    always @(posedge clk) begin
        c <= (c + 1);
        clk_div_reg <= c[15];
    end
        
    assign clk_div = clk_div_reg;
endmodule
