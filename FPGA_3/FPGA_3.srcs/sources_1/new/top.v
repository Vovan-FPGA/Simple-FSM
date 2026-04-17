`timescale 1 ns / 1 ps

module top(
    input CLK100MHZ, CPU_RESETN,
    input [5:0] SW,
    input BTNC,
    output [7:0] LED,
    output [6:0] SEG,
    output [7:0] AN
);

reg [31:0] sh_reg = 0;
reg [3:0] funk = 0;
reg [3:0] Y,Y1;
wire clk;
wire btn1;

reg [7:0] AN_MASK;
reg [3:0] next_funk;  

parameter [1:0] START_STATE = 2'b00,
                STEP_STATE  = 2'b01,
                JMP_STATE   = 2'b10;

reg [1:0] current_state;
reg [1:0] next_state;

reg [3:0] leg_reg;


always @(posedge CLK100MHZ or negedge CPU_RESETN) begin
    if (~CPU_RESETN) begin
        current_state <= START_STATE;
        funk <= 4'h0;  
    end else begin
        current_state <= next_state;
        funk <= next_funk; 
    end
end


always @(*) begin
    case (current_state)
        START_STATE: begin
            if (SW[4]) 
                next_state = JMP_STATE;
            else 
                next_state = STEP_STATE;
        end
        
        STEP_STATE: begin
            if (~CPU_RESETN)
                next_state = START_STATE;
            else if (SW[4])
                next_state = JMP_STATE;
            else
                next_state = STEP_STATE;
        end
        
        JMP_STATE: begin
            if (~CPU_RESETN)
                next_state = START_STATE;
            else if (SW[4])
                next_state = JMP_STATE;
            else 
                next_state = STEP_STATE;
        end
        
        default: next_state = START_STATE;
    endcase
end


always @(*) begin
    next_funk = funk;
    
    case (current_state)
        START_STATE: begin 
            if (1'b1) begin  
                if(SW[5])
                    next_funk = funk - 1;
                else
                    next_funk = funk + 1;
            end
        end
        STEP_STATE: begin 
            if(btn1) begin 
                if(SW[5])
                    next_funk = funk - 1;
                else
                    next_funk = funk + 1;
            end
        end
        JMP_STATE: begin 
            if(btn1) begin
                next_funk = SW[3:0]; 
            end
        end
        default: next_funk = funk;
    endcase
end


always @(posedge CLK100MHZ or negedge CPU_RESETN) begin
    if (~CPU_RESETN) begin
        sh_reg <= 0;
        AN_MASK <= 8'b11111111;
    end else begin
        case (current_state)
            START_STATE: begin 
                if (1'b1) begin
                    sh_reg <= {sh_reg[27:0], Y};
                    AN_MASK <= {AN_MASK[6:0], 1'b0};
                end
            end
            STEP_STATE: begin 
                if(btn1) begin 
                    sh_reg <= {sh_reg[27:0], Y};
                    AN_MASK <= {AN_MASK[6:0], 1'b0};
                end
            end
            JMP_STATE: begin 
                if(btn1) begin
                    sh_reg <= {sh_reg[27:0], Y};
                    AN_MASK <= {AN_MASK[6:0], 1'b0};
                end
            end
            default: begin
                
            end
        endcase
    end
end


always @(*) begin
    case (funk)
        4'h0: Y = 4'hE;  
        4'h1: Y = 4'h9;  
        4'h2: Y = 4'h5;  
        4'h3: Y = 4'h2;  
        4'h4: Y = 4'h8;  
        4'h5: Y = 4'h9;  
        4'h6: Y = 4'h0;  
        4'h7: Y = 4'h3;  
        4'h8: Y = 4'h1;  
        4'h9: Y = 4'h4;  
        4'hA: Y = 4'h3;  
        4'hB: Y = 4'hB;  
        4'hC: Y = 4'h5;  
        4'hD: Y = 4'h1;  
        4'hE: Y = 4'h4;  
        4'hF: Y = 4'hE;  
        default: Y = 4'h0;
    endcase
end
always @(*) begin
    case (leg_reg)
        4'h0: Y1 = 4'hE;
        4'h1: Y1 = 4'h9;
        4'h2: Y1 = 4'h5;
        4'h3: Y1 = 4'h2;
        4'h4: Y1 = 4'h8;
        4'h5: Y1 = 4'h9;
        4'h6: Y1 = 4'h0;
        4'h7: Y1 = 4'h3;
        4'h8: Y1 = 4'h1;
        4'h9: Y1 = 4'h4;
        4'hA: Y1 = 4'h3;
        4'hB: Y1 = 4'hB;
        4'hC: Y1 = 4'h5;
        4'hD: Y1 = 4'h1;
        4'hE: Y1 = 4'h4;
        4'hF: Y1 = 4'hE;
        default: Y = 4'h0;
    endcase
end

always @(posedge clk)begin 
    if(SW[5])
        leg_reg <= next_funk + 1;
    else
        leg_reg <= next_funk - 1;
end

assign LED[3:0] = Y1;
assign LED[7:4] = leg_reg;


FILTER #(.size(3'b001)) flt(
    .CLK(CLK100MHZ),
    .CLOCK_ENABLE(1'b1),
    .IN_SIGNAL(BTNC),
    .OUT_SIGNAL(),
    .OUT_SIGNAL_ENABLE(btn1)
); 

SevenSegmentLED led(
    .clk(clk),
    .RESET(~CPU_RESETN),
    .NUMBER(sh_reg),
    .AN_MASK(AN_MASK),
    .AN(AN),
    .SEG(SEG)
);

clk_div div(
    .clk(CLK100MHZ),
    .clk_div(clk)
    );

endmodule