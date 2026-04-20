`ifndef SPI_ENVIRONMENT_SV
`define SPI_ENVIRONMENT_SV

class spi_environment extends uvm_env;
    `uvm_component_utils(spi_environment)

    spi_agent      agt;
    spi_scoreboard scd;
    spi_coverage   cov;  // 커버리지 추가

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = spi_agent::type_id::create("agt", this);
        scd = spi_scoreboard::type_id::create("scd", this);
        cov = spi_coverage::type_id::create("cov", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        // 모니터의 데이터를 스코어보드와 커버리지 양쪽으로 뿌려줌
        agt.ap.connect(scd.ap_imp_mon);
        agt.ap.connect(
            cov.analysis_export); // uvm_subscriber는 기본 export가 있음
    endfunction
endclass

`endif
