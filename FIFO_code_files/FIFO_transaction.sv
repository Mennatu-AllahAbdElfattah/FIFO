package transaction_pkg;

    class FIFO_transaction;
        int RD_EN_ON_DIST, WR_EN_ON_DIST;
        
        // class variables declaration
        parameter FIFO_WIDTH = 16;
        parameter FIFO_DEPTH = 8;
        localparam max_fifo_addr = $clog2(FIFO_DEPTH);

        rand logic [FIFO_WIDTH-1:0] data_in;
        rand logic rst_n, wr_en, rd_en;
        logic [FIFO_WIDTH-1:0] data_out;
        logic wr_ack, overflow;
        logic full, empty, almostfull, almostempty, underflow;
        
        // constructor
        function new(int rd_en_dist = 30, wr_en_dist = 70);
            this.RD_EN_ON_DIST = rd_en_dist;
            this.WR_EN_ON_DIST = wr_en_dist;
        endfunction

        // constraints
        constraint reset_c { rst_n dist{0 := 2, 1 := 98}; }
        constraint wr_en_c { wr_en dist{0 := 100-WR_EN_ON_DIST, 1 := WR_EN_ON_DIST}; }
        constraint rd_en_c { rd_en dist{0 := 100-RD_EN_ON_DIST, 1 := RD_EN_ON_DIST}; }
    endclass

endpackage
