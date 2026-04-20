`ifndef SPI_MONITOR_SV
`define SPI_MONITOR_SV

class spi_monitor extends uvm_monitor;
    `uvm_component_utils(spi_monitor)

    virtual spi_if s_if;
    uvm_analysis_port #(spi_sequence_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction  //new()

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db#(virtual spi_if)::get(this, "", "s_if", s_if))
            `uvm_fatal(get_type_name(),
                       "monitor에서 uvm_config_db error 발생")
    endfunction

    virtual task run_phase(uvm_phase phase);
        forever begin
            `uvm_info(get_type_name(), "***** SPI MONITORING *****", UVM_MEDIUM)
            collect_transaction();
        end
    endtask  //run_phase

    virtual function void connect_phase(uvm_phase phase);
    endfunction

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
    endfunction

    virtual task collect_transaction();
        spi_sequence_item mon_item;
        mon_item = spi_sequence_item::type_id::create("mon_item");
        @(negedge s_if.cs_n);
        `uvm_info(get_type_name(), "********** MONITORING START **********",
                  UVM_MEDIUM)
        mon_item.m_tx_data = s_if.mon_cb.m_tx_data;
        mon_item.s_tx_data = s_if.mon_cb.s_tx_data;
        mon_item.cpol          = s_if.mon_cb.cpol;
        mon_item.cpha          = s_if.mon_cb.cpha;
        mon_item.clk_div       = s_if.mon_cb.clk_div;
        `uvm_info(get_type_name(),
                  $sformatf("MONITORING : m_tx_data=%0d, s_tx_data=%0d",
                            mon_item.m_tx_data, mon_item.s_tx_data), UVM_MEDIUM)

        @(posedge s_if.mon_cb.s_done);
        @(s_if.mon_cb);
        mon_item.m_rx_data = s_if.mon_cb.m_rx_data;
        mon_item.s_rx_data = s_if.mon_cb.s_rx_data;
        `uvm_info(get_type_name(),
                  $sformatf("MONITORING : m_rx_data=%0d, s_rx_data=%0d",
                            mon_item.m_rx_data, mon_item.s_rx_data), UVM_MEDIUM)
        uvm_event_pool::get_global("mon_ready").trigger();
        ap.write(mon_item);
        @(s_if.mon_cb);
    endtask  //collect_transaction

endclass  //component

`endif
