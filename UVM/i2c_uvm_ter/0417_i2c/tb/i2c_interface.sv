interface i2c_if (
    input clk,
    input reset
);

    logic       cmd_start;
    logic       cmd_write;
    logic       cmd_read;
    logic       cmd_stop;
    logic [7:0] m_tx_data;
    logic       ack_in;

    logic [7:0] m_rx_data;
    logic       done;
    logic       ack_out;
    logic       busy;

    logic [6:0] slave_addr;
    logic [7:0] s_tx_data;

    logic [7:0] s_rx_data;
    logic       rx_done;

    wire        scl;
    wire        sda;


    clocking drv_cb @(posedge clk);
        default input #1step output #0;
        output cmd_start;
        output cmd_write;
        output cmd_read;
        output cmd_stop;
        output m_tx_data;
        output ack_in;
        output slave_addr;
        output s_tx_data;
        input m_rx_data;
        input done;
        input ack_out;
        input busy;
        input s_rx_data;
        input rx_done;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #1step;
        input cmd_start;
        input cmd_write;
        input cmd_read;
        input cmd_stop;
        input m_tx_data;
        input ack_in;
        input slave_addr;
        input s_tx_data;
        input m_rx_data;
        input done;
        input ack_out;
        input busy;
        input s_rx_data;
        input rx_done;
        input scl;
        input sda;
    endclocking

    modport mp_drv(clocking drv_cb, input clk, input reset);
    modport mp_mon(clocking mon_cb, input clk, input reset);

endinterface
