`ifndef SPI_TEST_SV
`define SPI_TEST_SV

class spi_test extends uvm_test;
    `uvm_component_utils(spi_test)

    spi_environment env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction  //new()

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = spi_environment::type_id::create("env", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
    endfunction

    virtual task run_phase(uvm_phase phase);
        // 변수 타입은 부모로 두되, 실제 객체는 실행 로직이 있는 mode0_sequence로 생성!
        spi_base_sequence seq;
        seq = mode0_sequence::type_id::create("seq");

        phase.raise_objection(this);
        `uvm_info(get_type_name(), "SPI Mode 0 테스트 시작!", UVM_LOW)
        seq.start(env.agt.sqr);
        `uvm_info(get_type_name(), "SPI Mode 0 테스트 완료!", UVM_LOW)
        phase.drop_objection(this);
    endtask

    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
    endfunction

endclass  //component

`endif
