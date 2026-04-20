`ifndef SPI_DRIVER_SV
`define SPI_DRIVER_SV

class spi_driver extends uvm_driver #(spi_sequence_item);
    `uvm_component_utils(spi_driver)

    virtual spi_if s_if;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction  //new()

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual spi_if)::get(this, "", "s_if", s_if)) begin
            `uvm_fatal(get_type_name(),
                       "master driver에서 s_if 생성 오류");
        end
    endfunction

    virtual function void connect_phase(uvm_phase phase);
    endfunction

    virtual task run_phase(uvm_phase phase);
        spi_init();
        wait (s_if.reset == 0);
        forever begin
            spi_sequence_item item;
            seq_item_port.get_next_item(item);
            `uvm_info(get_type_name(), $sformatf(
                      "DRIVER 아이템 수신 완료 : m_tx_data = %0d, s_tx_data = %0d",
                      item.m_tx_data,
                      item.s_tx_data
                      ), UVM_MEDIUM)
            drive_spi(item);
            // 모니터가 트리거할 때까지 대기
            uvm_event_pool::get_global("mon_ready").wait_trigger();
            seq_item_port.item_done(item);
        end
    endtask  //run_phase

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
    endfunction

    virtual task spi_init();
        s_if.m_drv_cb.start <= 1'b0;
    endtask  //spi_init

    virtual task drive_spi(spi_sequence_item item);
        //slave tx_data setting
        s_if.s_drv_cb.s_tx_data <= item.s_tx_data;

        // 2. Master 제어 신호 세팅
        s_if.m_drv_cb.cpol    <= item.cpol;
        s_if.m_drv_cb.cpha    <= item.cpha;
        s_if.m_drv_cb.clk_div <= item.clk_div;
        s_if.m_drv_cb.m_tx_data <= item.m_tx_data;

        `uvm_info(
            get_type_name(),
            $sformatf(
                "DRIVER DATA SET COMPLET : cpol=%0d, cpha=%0d, clk_div=%0d, m_tx_data=%0d,  s_tx_data=%0d",
                item.cpol, item.cpha, item.clk_div, item.m_tx_data,
                item.s_tx_data), UVM_MEDIUM)

        //start
        @(s_if.m_drv_cb);
        s_if.m_drv_cb.start <= 1'b1;
        @(s_if.m_drv_cb);
        s_if.m_drv_cb.start <= 1'b0;

        //통신 완료 대기 (Master의 done 신호 감시)
        wait (s_if.m_drv_cb.m_done == 1'b1);
        repeat (3) @(s_if.m_drv_cb);

        item.m_rx_data = s_if.m_drv_cb.m_rx_data;
        item.s_rx_data = s_if.s_drv_cb.s_rx_data;
    endtask  //drive

endclass  //component

`endif
