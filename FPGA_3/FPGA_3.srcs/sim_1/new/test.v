`timescale 1ns / 1ps

module test3();

reg clk = 0;
always #10 clk = ~clk;

reg [3:0] SW = 0;
reg b = 0;
wire [6:0] SEG;
wire [7:0] AN;

initial 
begin 
    $display("Старт симуляции");
    
    // Простая стимуляция
    #100 b = 1;
    #20  b = 0;
    
    // Короткое время симуляции для диагностики
    #1000;
    
    $display("Симуляция завершена в %t ns", $time);
    $finish;
end

top utt(
     .CLK100MHZ(clk),
     .rst(0),
     .SW(SW),
     .BTNC(b),
     .SEG(SEG),
     .AN(AN)
    );
endmodule