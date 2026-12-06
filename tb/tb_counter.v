
`timescale 1ns/1ps

module tb_counter;
    reg        clk;
    reg        rst;
    reg        en;
    wire [7:0] count;

    counter uut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .count(count)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100 MHz clock (10 ns period)
    end

    initial begin
        $dumpfile("counter_wave.vcd");
        $dumpvars(0, tb_counter);

        // 1. Assert active-high reset
        rst = 1; en = 0; #20;
        // 2. Release reset, hold (en = 0)
        rst = 0; en = 0; #20;
        // 3. Enable counting (en = 1)
        en = 1;          #100;
        // 4. Pause counting (en = 0)
        en = 0;          #30;
        // 5. Resume counting (en = 1)
        en = 1;          #40;
        // 6. Mid-count reset check
        rst = 1;         #20;
        rst = 0;         #30;
        $finish;
    end
endmodule
