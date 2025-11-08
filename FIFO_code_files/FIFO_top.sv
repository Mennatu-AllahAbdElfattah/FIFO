module TOP_MODULE();

    // Clock generation
    bit clk;
    initial begin
        clk = 0;
        forever #1 clk = ~clk;
    end

    // Interface instance
    FIFO_IF intf_inst(clk);

    // DUT instance
    FIFO DUT(intf_inst.DUT);

    // Testbench instance
    FIFO_TB TB(intf_inst.TEST);

    // Monitor instance
    FIFO_MON MON(intf_inst.MON);

    // Bind assertions
    bind FIFO FIFO_SVA assert_inst(intf_inst.SVA); 

endmodule
