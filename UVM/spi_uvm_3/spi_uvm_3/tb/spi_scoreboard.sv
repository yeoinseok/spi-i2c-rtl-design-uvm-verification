`ifndef SPI_SCORE_BOARD_SV
`define SPI_SCORE_BOARD_SV

`uvm_analysis_imp_decl(_mon)

class spi_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(spi_scoreboard)

    uvm_analysis_imp_mon #(spi_sequence_item, spi_scoreboard) ap_imp_mon;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction  //new()

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp_mon = new("ap_imp_mon", this);
    endfunction

    virtual function void write_mon(spi_sequence_item item);
        bit error = 0;

        // 1. Master -> Slave 체크
        if (item.m_tx_data !== item.s_rx_data) begin
            `uvm_error("FAIL_MS",
                       $sformatf("M->S 데이터 불일치! M_TX: %0d, S_RX: %0d",
                                 item.m_tx_data, item.s_rx_data))
            error = 1;
        end

        // 2. Slave -> Master 체크
        if (item.s_tx_data !== item.m_rx_data) begin
            `uvm_error("FAIL_SM",
                       $sformatf("S->M 데이터 불일치! S_TX: %0d, M_RX: %0d",
                                 item.s_tx_data, item.m_rx_data))
            error = 1;
        end

        if (!error) begin
            `uvm_info("PASS",
                      $sformatf("통신 성공! M_DATA: %0d, S_DATA: %0d",
                                item.m_tx_data, item.s_tx_data), UVM_LOW)
        end
    endfunction

    virtual function void connect_phase(uvm_phase phase);
    endfunction

    virtual task run_phase(uvm_phase phase);
    endtask  //run_phase

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
    endfunction

endclass  //component

`endif
