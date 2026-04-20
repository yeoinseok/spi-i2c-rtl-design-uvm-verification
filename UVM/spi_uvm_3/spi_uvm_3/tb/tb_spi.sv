`ifndef TB_TOP_SV
`define TB_TOP_SV

// 1. UVM 기본 로드
`include "uvm_macros.svh"
import uvm_pkg::*;

// 2. 우리가 만든 패키지와 인터페이스 로드
`include "spi_interface.sv"  // 인터페이스는 모듈 계층이므로 include 필요
import spi_pkg::*;           // 패키지 내 모든 클래스(test, env 등)를 가져옴

module tb_spi;

    // --- 클럭 및 리셋 신호 생성 ---
    logic clk;
    logic reset;

    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // 100MHz
    end

    initial begin
        reset = 1;
        #20 reset = 0;  // 초기 리셋 해제
    end

    // --- 인터페이스 인스턴스화 ---
    spi_if s_if (
        clk,
        reset
    );

    // --- DUT (Design Under Test) 인스턴스화 및 연결 ---
    // 실제 설계하신 모듈의 포트 이름에 맞춰 매핑하세요.
    spi_master u_spi_master (
        .clk    (clk),
        .reset  (reset),
        .cpol   (s_if.cpol),
        .cpha   (s_if.cpha),
        .clk_div(s_if.clk_div),
        .start  (s_if.start),
        .tx_data(s_if.m_tx_data),
        .rx_data(s_if.m_rx_data),
        .done   (s_if.m_done),
        .busy   (s_if.m_busy),
        .cs_n   (s_if.cs_n),
        .sclk   (s_if.sclk),
        .mosi   (s_if.mosi),
        .miso   (s_if.miso)
    );


    spi_slave u_spi_slave (
        .clk     (clk),
        .reset   (reset),
        .cs_n    (s_if.cs_n),
        .sclk    (s_if.sclk),
        .mosi    (s_if.mosi),
        .miso    (s_if.miso),
        .rx_data (s_if.s_tx_data),
        .tx_data (s_if.s_rx_data),
        .spi_done(s_if.s_done),
        .spi_busy(s_if.s_busy)
    );

    // --- UVM 환경 실행 ---
    initial begin
        // 1. 가상 인터페이스를 uvm_config_db에 등록
        // 드라이버와 모니터가 s_if를 꺼내 쓸 수 있도록 함
        uvm_config_db#(virtual spi_if)::set(null, "*", "s_if", s_if);

        // 2. 파형 덤프 설정 (Vivado/Xcelium 등 시뮬레이터 공통)
        $dumpfile("spi_test.vcd");
        $dumpvars(0, tb_spi);

        // 3. 테스트 시작
        // 시뮬레이터 실행 인자로 +UVM_TESTNAME=spi_test를 주지 않아도 기본 실행됨
        run_test("spi_test");
    end

endmodule

`endif
