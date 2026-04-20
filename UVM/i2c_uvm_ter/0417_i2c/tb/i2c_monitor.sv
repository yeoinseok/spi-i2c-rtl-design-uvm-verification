`ifndef I2C_MONITOR_SV
`define I2C_MONITOR_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "i2c_seq_item.sv"

class i2c_monitor extends uvm_component;
    `uvm_component_utils(i2c_monitor)

    uvm_analysis_port #(i2c_seq_item) ap;
    virtual i2c_if vif;

    // READ 트랜잭션 진행중 플래그
    bit pending_read;
    bit pending_write;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        pending_read  = 1'b0;
        pending_write = 1'b0;
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db#(virtual i2c_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal(get_type_name(),
                       "monitor에서 uvm_config_db 에러 발생.")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        `uvm_info(get_type_name(), "I2C 버스 모니터링 시작.........",
                  UVM_MEDIUM)

        forever begin
            collect_transaction();
        end
    endtask

    task collect_transaction();
        i2c_seq_item tx;
        @(vif.mon_cb);

        // ─── cmd_read 펄스 감지 → 플래그 SET ─────────
        // (1클럭 펄스라서 done 올라올 때까지 기억해야 함)
        if (vif.mon_cb.cmd_read === 1'b1) begin
            pending_read = 1'b1;
        end

        if (vif.mon_cb.cmd_write === 1'b1) begin
            pending_write = 1'b1;
        end

        // ─── WRITE 트랜잭션 관측 ─────────────────────
        if ( (vif.mon_cb.rx_done === 1'b1) ||
             (vif.mon_cb.done === 1'b1 && vif.mon_cb.ack_out === 1'b1 && pending_write === 1'b1))begin

            tx = i2c_seq_item::type_id::create("mon_write");
            tx.op_type = OP_WRITE;
            tx.slave_addr = vif.mon_cb.slave_addr;
            tx.data = vif.mon_cb.m_tx_data;
            tx.s_rx_data = vif.mon_cb.s_rx_data;
            tx.ack_out = vif.mon_cb.ack_out;
            tx.rx_done = vif.mon_cb.rx_done;  // NACK일 땐 0으로 기록됨
            ap.write(tx);

            pending_write = 1'b0;
        end

        // ─── READ 트랜잭션 관측 ──────────────────────
        // pending_read 플래그가 세워진 후 done이 뜨면 READ 완료
        if (vif.mon_cb.done === 1'b1 && pending_read === 1'b1) begin
            tx            = i2c_seq_item::type_id::create("mon_read");
            tx.op_type    = OP_READ;
            tx.slave_addr = vif.mon_cb.slave_addr;
            tx.data       = vif.mon_cb.s_tx_data;
            tx.m_rx_data  = vif.mon_cb.m_rx_data;
            tx.ack_out    = vif.mon_cb.ack_out;
            tx.done       = 1'b1;
            ap.write(tx);
            pending_read = 1'b0;
        end
    endtask

endclass

`endif
