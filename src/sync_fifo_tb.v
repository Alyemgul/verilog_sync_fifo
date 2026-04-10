`timescale 1ns/1ps

module sync_fifo_tb;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 16;
    parameter ADDR_WIDTH = 4;

    reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] data_in;
    wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;
    wire [ADDR_WIDTH:0] count;

    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty),
        .count(count)
    );

    // Dump waveforms
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, sync_fifo_tb);
    end

    // Clock generation
    always #5 clk = ~clk;

    // Task: write one value
    task fifo_write(input [DATA_WIDTH-1:0] val);
    begin
        @(posedge clk);
        wr_en   <= 1;
        rd_en   <= 0;
        data_in <= val;

        @(posedge clk);
        wr_en   <= 0;
        data_in <= 0;
    end
    endtask

    // Task: read one value
    task fifo_read;
    begin
        @(posedge clk);
        wr_en <= 0;
        rd_en <= 1;

        @(posedge clk);
        rd_en <= 0;
    end
    endtask

    integer i;

    initial begin
        clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        // Reset
        #12;
        rst = 0;

        // Test 1: initial writes
        fifo_write(8'h11);
        fifo_write(8'h22);
        fifo_write(8'h33);
        fifo_write(8'h44);

        // Test 2: reads
        fifo_read;
        fifo_read;

        // Test 3: alternating write/read
        fifo_write(8'h55);
        fifo_read;
        fifo_write(8'h66);
        fifo_read;

        // Test 4: fill FIFO completely
        for (i = 0; i < DEPTH; i = i + 1) begin
            fifo_write(i[7:0]);
        end

        // Test 5: try writing when full
        fifo_write(8'hAA);

        // Test 6: empty FIFO completely
        for (i = 0; i < DEPTH; i = i + 1) begin
            fifo_read;
        end

        // Test 7: try reading when empty
        fifo_read;

        // Test 8: simultaneous read/write
        fifo_write(8'hA1);
        fifo_write(8'hA2);

        @(posedge clk);
        wr_en   <= 1;
        rd_en   <= 1;
        data_in <= 8'hB1;

        @(posedge clk);
        wr_en   <= 0;
        rd_en   <= 0;
        data_in <= 0;

        #50;
        $finish;
    end

    initial begin
        $monitor("T=%0t rst=%b wr_en=%b rd_en=%b data_in=%h data_out=%h full=%b empty=%b count=%0d",
                 $time, rst, wr_en, rd_en, data_in, data_out, full, empty, count);
    end

endmodule