`timescale 1ns / 1ps

module real_i2c_top (
    input logic clk,
    input logic reset,

    input logic       cmd_start,
    input logic       cmd_write,
    input logic       cmd_read,
    input logic       cmd_stop,
    input logic [7:0] m_tx_data,
    input logic       ack_in,

    output logic [7:0] m_rx_data,
    output logic       done,
    output logic       ack_out,
    output logic       busy,

    input logic [6:0] slave_addr,
    input logic [7:0] s_tx_data,

    output logic [7:0] s_rx_data,
    output logic       rx_done,

    output logic scl,
    inout  wire  sda
);

    pullup (sda);

    i2c_master_top U_I2C_MASTER_TOP (
        .clk      (clk),
        .reset    (reset),
        .cmd_start(cmd_start),
        .cmd_write(cmd_write),
        .cmd_read (cmd_read),
        .cmd_stop (cmd_stop),
        .tx_data  (m_tx_data),
        .ack_in   (ack_in),
        .rx_data  (m_rx_data),
        .done     (done),
        .ack_out  (ack_out),
        .busy     (busy),
        .scl      (scl),
        .sda      (sda)
    );

    i2c_slave_top U_I2C_SLAVE_TOP (
        .clk       (clk),
        .reset     (reset),
        .slave_addr(slave_addr),
        .tx_data   (s_tx_data),
        .rx_data   (s_rx_data),
        .rx_done   (rx_done),
        .scl       (scl),
        .sda       (sda)
    );

endmodule
