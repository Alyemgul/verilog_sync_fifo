module sync_fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 16,
    parameter ADDR_WIDTH = 4
)(
    input  wire                  clk,
    input  wire                  rst,
    input  wire                  wr_en,
    input  wire                  rd_en,
    input  wire [DATA_WIDTH-1:0] data_in,
    output reg  [DATA_WIDTH-1:0] data_out,
    output wire                  full,
    output wire                  empty,
    output reg  [ADDR_WIDTH:0]   count
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [ADDR_WIDTH-1:0] wr_ptr;
    reg [ADDR_WIDTH-1:0] rd_ptr;

    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            wr_ptr   <= 0;
            rd_ptr   <= 0;
            count    <= 0;
            data_out <= 0;
        end else begin
            case ({wr_en, rd_en})

                2'b10: begin
                    // Write only
                    if (!full) begin
                        mem[wr_ptr] <= data_in;
                        if (wr_ptr == DEPTH-1)
                            wr_ptr <= 0;
                        else
                            wr_ptr <= wr_ptr + 1;

                        count <= count + 1;
                    end
                end

                2'b01: begin
                    // Read only
                    if (!empty) begin
                        data_out <= mem[rd_ptr];
                        if (rd_ptr == DEPTH-1)
                            rd_ptr <= 0;
                        else
                            rd_ptr <= rd_ptr + 1;

                        count <= count - 1;
                    end
                end

                2'b11: begin
                    // Simultaneous read and write
                    if (!full && !empty) begin
                        data_out    <= mem[rd_ptr];
                        mem[wr_ptr] <= data_in;

                        if (rd_ptr == DEPTH-1)
                            rd_ptr <= 0;
                        else
                            rd_ptr <= rd_ptr + 1;

                        if (wr_ptr == DEPTH-1)
                            wr_ptr <= 0;
                        else
                            wr_ptr <= wr_ptr + 1;

                        count <= count; // unchanged
                    end
                    else if (empty) begin
                        // FIFO empty: write valid, read ignored
                        mem[wr_ptr] <= data_in;
                        if (wr_ptr == DEPTH-1)
                            wr_ptr <= 0;
                        else
                            wr_ptr <= wr_ptr + 1;

                        count <= count + 1;
                    end
                    else if (full) begin
                        // FIFO full: read valid, write ignored
                        data_out <= mem[rd_ptr];
                        if (rd_ptr == DEPTH-1)
                            rd_ptr <= 0;
                        else
                            rd_ptr <= rd_ptr + 1;

                        count <= count - 1;
                    end
                end

                default: begin
                    // No operation
                    count <= count;
                end

            endcase
        end
    end

endmodule