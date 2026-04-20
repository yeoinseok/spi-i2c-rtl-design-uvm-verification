`ifndef SPI_AGENT_SV
`define SPI_AGENT_SV

class spi_agent extends uvm_agent;
    `uvm_component_utils(spi_agent)

    //spi_driver_slave drv_s;
    spi_driver drv;
    spi_monitor mon;

    uvm_sequencer #(spi_sequence_item) sqr;
    uvm_analysis_port #(spi_sequence_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction  //new()

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap  = new("ap", this);
        // 드라이버를 하나로 합치기로 했으니, 생성할 때도 통합된 드라이버 타입을 사용하세요.
        // 만약 spi_driver_master가 통합 드라이버라면 그대로 두셔도 됩니다.
        drv = spi_driver::type_id::create("drv", this);
        mon = spi_monitor::type_id::create("mon", this);
        sqr = uvm_sequencer#(spi_sequence_item)::type_id::create("sqr", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
        mon.ap.connect(this.ap);
    endfunction

    virtual task run_phase(uvm_phase phase);

    endtask  //run_phase

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
    endfunction

endclass  //component

`endif
