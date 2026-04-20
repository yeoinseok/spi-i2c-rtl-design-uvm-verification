interface spi_if(
    input clk,
    input reset
);
    // 1. Host(Master Side) <-> DUT Master
    logic       cpol;
    logic       cpha;
    logic [7:0] clk_div;
    logic       start;
    //master control signal
    logic [7:0] m_tx_data;
    logic [7:0] m_rx_data;
    logic       m_done;
    logic       m_busy;

    //SPI Bus
    logic       sclk;
    logic       cs_n;
    logic       mosi;
    logic       miso;

    //slave control signal
    logic [7:0] s_tx_data;
    logic [7:0] s_rx_data;
    logic       s_done;
    logic       s_busy;

    // 모드포트 분리
    modport master_drv(
        output cpol, cpha, clk_div, start, m_tx_data,
        input m_rx_data, m_done, m_busy
    );
    modport slave_drv(output s_tx_data, input s_rx_data, s_done, s_busy);

    // 클러킹 블록 분리
    clocking m_drv_cb @(posedge clk);
        default input #1 output #1;
        output cpol, cpha, start, clk_div, m_tx_data;
        input m_rx_data, m_done, m_busy;
    endclocking

    clocking s_drv_cb @(posedge clk);
        default input #1 output #1;
        output s_tx_data;
        input s_rx_data, s_done, s_busy;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #1;
        input sclk, cs_n, mosi, miso;
        input cpol, cpha, clk_div, start, m_tx_data, m_rx_data, m_done, m_busy;
        input s_tx_data, s_rx_data, s_done, s_busy;
    endclocking

endinterface
