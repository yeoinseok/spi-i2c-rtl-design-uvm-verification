`ifndef SPI_DRIVER_SLAVE_SV
`define SPI_DRIVER_SLAVE_SV

class spi_driver_slave extends uvm_driver #(spi_sequence_item);
    `uvm_component_utils(spi_driver_slave)

    virtual spi_interface s_if;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction  //new()

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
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
