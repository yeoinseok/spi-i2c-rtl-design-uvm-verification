`ifndef I2C_DRIVER_SV
`define I2C_DRIVER_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "i2c_seq_item.sv"

class i2c_driver extends uvm_driver #(i2c_seq_item);
    `uvm_component_utils(i2c_driver)
    virtual i2c_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual i2c_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(),
                       "driver에서 uvm_config_db 에러 발생.")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        i2c_bus_init();
        wait (vif.reset == 0);
        `uvm_info(get_type_name(),
                  "리셋 해제 확인. 트랜젝션 대기 중", UVM_MEDIUM)

        forever begin
            i2c_seq_item tx;
            seq_item_port.get_next_item(tx);
            driver_i2c(tx);
            seq_item_port.item_done();
        end
    endtask

    // ─── 버스 초기화 ──────────────────────────────────
    task i2c_bus_init();
        vif.drv_cb.cmd_start <= 1'b0;
        vif.drv_cb.cmd_write <= 1'b0;
        vif.drv_cb.cmd_read  <= 1'b0;
        vif.drv_cb.cmd_stop  <= 1'b0;
        vif.drv_cb.m_tx_data <= 8'h00;
        vif.drv_cb.ack_in    <= 1'b1;
        vif.drv_cb.slave_addr <= 7'h12;
        vif.drv_cb.s_tx_data <= 8'h00;
    endtask

    // ─── 메인 드라이버 task ────────────────────────────
    task driver_i2c(i2c_seq_item tx);
        @(vif.drv_cb);
        while (vif.drv_cb.busy) @(vif.drv_cb);

        // 슬레이브 설정 (TB가 미리 세팅)
        //vif.drv_cb.slave_addr <= tx.slave_addr;
        vif.drv_cb.s_tx_data  <= tx.data;   // READ 시 슬레이브가 돌려줄 값

        // 1. START 명령
        do_pulse_start();
        wait_done();

        // 2. 슬레이브 주소 + R/W 비트 전송
        vif.drv_cb.m_tx_data <= {tx.slave_addr, tx.op_type};
        do_pulse_write();
        wait_done();
        tx.ack_out = vif.drv_cb.ack_out;

        //*******************************디버깅용
        //*************************
        //*************************
        //*************************
        `uvm_info(
            "SPY",
            $sformatf(
                "주소: %0h | 실제 SDA 선 상태: %b | 마스터가 뱉은 ack_out: %b",
                tx.slave_addr, vif.sda, vif.drv_cb.ack_out), UVM_NONE)
        //*****************************************************
        //*****************************************************
        //*****************************************************
        //*****************************************************
        //*****************************************************
        //*****************************************************

        // 주소 NACK 받으면 바로 STOP
        if (vif.drv_cb.ack_out == 1'b1) begin
            do_pulse_stop();
            wait_done();
            `uvm_info(get_type_name(), $sformatf("NACK 수신 → STOP: %s",
                                                 tx.convert2string()),
                      UVM_MEDIUM)
            return;
        end

        // 3. 데이터 전송 (WRITE or READ)
        if (tx.op_type == OP_WRITE) begin
            vif.drv_cb.m_tx_data <= tx.data;
            do_pulse_write();
            wait_done();
        end else begin
            vif.drv_cb.ack_in <= 1'b1;
            //vif.drv_cb.ack_in <= tx.ack_val;
            do_pulse_read();
            wait_done();
            tx.m_rx_data = vif.drv_cb.m_rx_data;
        end

        // 4. STOP
        do_pulse_stop();
        wait_done();

        // 슬레이브 수신 값 캡처 (WRITE 검증용)
        tx.s_rx_data = vif.drv_cb.s_rx_data;

        `uvm_info(get_type_name(), $sformatf("drv i2c 구동 완료: %s",
                                             tx.convert2string()), UVM_MEDIUM)
    endtask

    // ─── 1클럭 펄스 생성 task들 ────────────────────────
    task do_pulse_start();
        @(vif.drv_cb);
        vif.drv_cb.cmd_start <= 1'b1;
        @(vif.drv_cb);
        vif.drv_cb.cmd_start <= 1'b0;
    endtask

    task do_pulse_write();
        @(vif.drv_cb);
        vif.drv_cb.cmd_write <= 1'b1;
        @(vif.drv_cb);
        vif.drv_cb.cmd_write <= 1'b0;
    endtask

    task do_pulse_read();
        @(vif.drv_cb);
        vif.drv_cb.cmd_read <= 1'b1;
        @(vif.drv_cb);
        vif.drv_cb.cmd_read <= 1'b0;
    endtask

    task do_pulse_stop();
        @(vif.drv_cb);
        vif.drv_cb.cmd_stop <= 1'b1;
        @(vif.drv_cb);
        vif.drv_cb.cmd_stop <= 1'b0;
    endtask

    // ─── done 신호 대기 ───────────────────────────────
    task wait_done();
        @(posedge vif.done);
        @(vif.drv_cb);
    endtask

endclass

`endif
