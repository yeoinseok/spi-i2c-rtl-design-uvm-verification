`ifndef SPI_SEQUENCE_ITEM_SV
`define SPI_SEQUENCE_ITEM_SV

class spi_sequence_item extends uvm_sequence_item;

    function new(string name = "spi_sequence_item");
        super.new(name);
    endfunction

    // 1. Host(Master Side) <-> DUT Master
    // CPU가 SPI Master를 제어하기 위한 포트
    rand bit       cpol;
    rand bit       cpha;
    rand bit [7:0] clk_div;
    bit            start;
    rand bit [7:0] m_tx_data;
    bit      [7:0] m_rx_data;
    bit            m_done;
    bit            m_busy;

    // 3. Host(Slave Side) <-> DUT Slave
    // Slave Driver가 응답 데이터를 미리 넣어주기 위한 포트
    rand bit [7:0] s_tx_data;
    bit      [7:0] s_rx_data;
    bit            s_done;
    bit            s_busy;

    // clk_div 제약 조건 추가
    constraint c_clk_div {
        clk_div >= 8'd3;
        clk_div <= 8'd16;
    }

    // 3. UVM Automation Macros
    `uvm_object_utils_begin(spi_sequence_item)
        `uvm_field_int(cpol, UVM_ALL_ON)
        `uvm_field_int(cpha, UVM_ALL_ON)
        `uvm_field_int(clk_div, UVM_ALL_ON)
        `uvm_field_int(start, UVM_ALL_ON)
        `uvm_field_int(m_tx_data, UVM_ALL_ON)
        `uvm_field_int(m_rx_data, UVM_ALL_ON)
        `uvm_field_int(m_done, UVM_ALL_ON)
        `uvm_field_int(m_busy, UVM_ALL_ON)
        `uvm_field_int(s_tx_data, UVM_ALL_ON)
        `uvm_field_int(s_rx_data, UVM_ALL_ON)
        `uvm_field_int(s_done, UVM_ALL_ON)
        `uvm_field_int(s_busy, UVM_ALL_ON)
    `uvm_object_utils_end

endclass  //component

`endif
