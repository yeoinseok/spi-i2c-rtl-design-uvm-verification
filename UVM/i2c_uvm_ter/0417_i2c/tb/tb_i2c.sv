`include "uvm_macros.svh"
import uvm_pkg::*;

`include "i2c_interface.sv"
`include "i2c_seq_item.sv"
`include "i2c_sequence.sv"
`include "i2c_driver.sv"
`include "i2c_monitor.sv"
`include "i2c_agent.sv"
`include "i2c_scoreboard.sv"
`include "i2c_coverage.sv"
`include "i2c_env.sv"
`include "i2c_test.sv"

module tb_i2c ();
    logic clk;
    logic reset;

    always #5 clk = ~clk;

    i2c_if vif (
        .clk  (clk),
        .reset(reset)
    );

    real_i2c_top dut (
        .clk       (clk),
        .reset     (reset),
        .cmd_start (vif.cmd_start),
        .cmd_write (vif.cmd_write),
        .cmd_read  (vif.cmd_read),
        .cmd_stop  (vif.cmd_stop),
        .m_tx_data (vif.m_tx_data),
        .ack_in    (vif.ack_in),
        .m_rx_data (vif.m_rx_data),
        .done      (vif.done),
        .ack_out   (vif.ack_out),
        .busy      (vif.busy),
        .slave_addr(7'h12),
        .s_tx_data (vif.s_tx_data),
        .s_rx_data (vif.s_rx_data),
        .rx_done   (vif.rx_done),
        .scl       (vif.scl),
        .sda       (vif.sda)
    );

    pullup (vif.sda);
    pullup (vif.scl);

    initial begin
        clk   = 0;
        reset = 1;
        repeat (10) @(posedge clk);
        reset = 0;
    end

    initial begin
        uvm_config_db#(virtual i2c_if)::set(null, "*", "vif", vif);
        run_test();
    end

    initial begin
        $fsdbDumpfile("i2c_sim.fsdb");
        $fsdbDumpvars(0, tb_i2c, "+all");
    end
endmodule
