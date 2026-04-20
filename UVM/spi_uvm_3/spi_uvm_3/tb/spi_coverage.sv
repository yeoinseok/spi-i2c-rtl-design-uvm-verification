`ifndef SPI_COVERAGE_SV
`define SPI_COVERAGE_SV

class spi_coverage extends uvm_subscriber #(spi_sequence_item);
    `uvm_component_utils(spi_coverage)

    spi_sequence_item item;

    
    covergroup spi_cg;
        option.per_instance = 1;

        CPOL: coverpoint item.cpol;
        CPHA: coverpoint item.cpha;
        MODE: cross CPOL, CPHA;

        CLK_DIV: coverpoint item.clk_div {
            bins low = {[3 : 6]};
            bins mid = {[7 : 11]};
            bins high = {[12 : 16]};
        }

        DATA: coverpoint item.m_tx_data {bins all_data[] = {[0 : 255]};}

        DIV_x_DATA: cross CLK_DIV, DATA;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        spi_cg = new();
    endfunction

    virtual function void write(spi_sequence_item t);
        this.item = t;
        spi_cg.sample();
    endfunction

    // 시뮬레이션 종료 시점에 호출되어 로그에 커버리지 결과 출력
    virtual function void report_phase(uvm_phase phase);
        string msg;
        super.report_phase(phase);

        msg = {
            "\n==========================================================\n",
            "                SPI FUNCTIONAL COVERAGE REPORT             \n",
            "==========================================================\n",
            $sformatf(
                "  Total Coverage    |  %6.2f %%                           \n",
                spi_cg.get_inst_coverage()
            ),
            "----------------------------------------------------------\n",
            $sformatf(
                "  [1] SPI Modes     |  %6.2f %% (00, 01, 10, 11)          \n",
                spi_cg.MODE.get_inst_coverage()
            ),
            $sformatf(
                "  [2] Clock Div     |  %6.2f %% (Range: 3-16)             \n",
                spi_cg.CLK_DIV.get_inst_coverage()
            ),
            $sformatf(
                "  [3] Data Patterns |  %6.2f %% (0 to 255)               \n",
                spi_cg.DATA.get_inst_coverage()
            ),
            $sformatf(
                "  [4] Div x Data    |  %6.2f %% (Speed vs Pattern)       \n",
                spi_cg.DIV_x_DATA.get_inst_coverage()
            ),
            "=========================================================="
        };
        `uvm_info(get_type_name(), msg, UVM_LOW)
    endfunction

endclass

`endif
