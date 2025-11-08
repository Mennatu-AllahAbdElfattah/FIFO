package cover_pkg;

    // import needed pkgs
    import transaction_pkg::*;

    class FIFO_coverage;

        // giving handles
        FIFO_transaction F_cvg_txn;

        // covergroup
        covergroup cvg;
            write_cp       : coverpoint F_cvg_txn.wr_en;
            read_cp        : coverpoint F_cvg_txn.rd_en;
            full_cp        : coverpoint F_cvg_txn.full;
            empty_cp       : coverpoint F_cvg_txn.empty;
            almostfull_cp  : coverpoint F_cvg_txn.almostfull;
            almostempty_cp : coverpoint F_cvg_txn.almostempty;
            overflow_cp    : coverpoint F_cvg_txn.overflow;
            underflow_cp   : coverpoint F_cvg_txn.underflow;
            acknowledge_cp : coverpoint F_cvg_txn.wr_ack;
            rst_cp         : coverpoint F_cvg_txn.rst_n;

            empty_cr       : cross write_cp, read_cp, empty_cp;
            almostfull_cr  : cross write_cp, read_cp, almostfull_cp;
            almostempty_cr : cross write_cp, read_cp, almostempty_cp;

            overflow_cr : cross write_cp, read_cp, overflow_cp {
                illegal_bins impossible_bin1 = binsof(write_cp) intersect {0} &&
                                             binsof(read_cp) intersect {0} &&
                                             binsof(overflow_cp) intersect {1};

                illegal_bins impossible_bin2 = binsof(write_cp) intersect {0} &&
                                             binsof(read_cp) intersect {1} &&
                                             binsof(overflow_cp) intersect {1};
            }

            underflow_cr : cross write_cp, read_cp, underflow_cp {
                illegal_bins impossible_bin1 = binsof(write_cp) intersect {1} &&
                                             binsof(read_cp) intersect {0} &&
                                             binsof(underflow_cp) intersect {1};

                illegal_bins impossible_bin2 = binsof(write_cp) intersect {0} &&
                                             binsof(read_cp) intersect {0} &&
                                             binsof(underflow_cp) intersect {1};
            }

            full_cr : cross write_cp, read_cp, full_cp {
                illegal_bins impossible_bin1 = binsof(write_cp) intersect {0} &&
                                             binsof(read_cp) intersect {1} &&
                                             binsof(full_cp) intersect {1};

                illegal_bins impossible_bin2 = binsof(write_cp) intersect {1} &&
                                             binsof(read_cp) intersect {1} &&
                                             binsof(full_cp) intersect {1};
            }

            acknowledge_cr : cross write_cp, read_cp, acknowledge_cp {
                illegal_bins impossible_bin1 = binsof(write_cp) intersect {0} &&
                                             binsof(read_cp) intersect {1} &&
                                             binsof(acknowledge_cp) intersect {1};

                illegal_bins impossible_bin2 = binsof(write_cp) intersect {0} &&
                                             binsof(read_cp) intersect {0} &&
                                             binsof(acknowledge_cp) intersect {1};
            }

        endgroup

        // constructor
        function new();
            F_cvg_txn = new();
            cvg = new();
        endfunction

        // sample_data
        function void sample_data(FIFO_transaction F_txn);
            F_cvg_txn = F_txn;
            cvg.sample();
        endfunction

    endclass

endpackage
