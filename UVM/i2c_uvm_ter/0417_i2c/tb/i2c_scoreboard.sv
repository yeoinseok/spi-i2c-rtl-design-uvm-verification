`ifndef I2C_SCOREBOARD_SV
`define I2C_SCOREBOARD_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "i2c_seq_item.sv"

class i2c_scoreboard extends uvm_component;
    `uvm_component_utils(i2c_scoreboard)
    uvm_analysis_imp #(i2c_seq_item, i2c_scoreboard) ap_imp;

    int num_write = 0;
    int num_read = 0;
    int num_nack = 0;
    int num_errors = 0;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap_imp = new("ap_imp", this);
    endfunction

    function void write(i2c_seq_item tx);
        // NACK 수신 케이스
        if (tx.op_type == OP_WRITE && tx.ack_out === 1'b1) begin
            num_nack++;
            `uvm_info(get_type_name(), $sformatf("NACK! addr=0x%02h",
                                                 tx.slave_addr), UVM_MEDIUM)
            return;
        end

        // WRITE 검증: 마스터가 쏜 값 == 슬레이브가 받은 값
        if (tx.op_type == OP_WRITE) begin
            num_write++;
            if (tx.data !== tx.s_rx_data) begin
                num_errors++;
                `uvm_error(get_type_name(),
                           $sformatf(
                               "WRITE FAIL! expected=0x%02h, s_rx_data=0x%02h",
                               tx.data, tx.s_rx_data))
            end else begin
                `uvm_info(get_type_name(), $sformatf(
                          "WRITE PASS! expected=0x%02h, s_rx_data=0x%02h",
                          tx.data,
                          tx.s_rx_data
                          ), UVM_MEDIUM)
            end
        end

        // READ 검증: 슬레이브가 준비한 값 == 마스터가 받은 값
        else if (tx.op_type == OP_READ) begin
            num_read++;
            if (tx.data !== tx.m_rx_data) begin
                num_errors++;
                `uvm_error(get_type_name(),
                           $sformatf(
                               "READ FAIL! expected=0x%02h, m_rx_data=0x%02h",
                               tx.data, tx.m_rx_data))
            end else begin
                `uvm_info(get_type_name(), $sformatf(
                          "READ PASS! expected=0x%02h, m_rx_data=0x%02h",
                          tx.data,
                          tx.m_rx_data
                          ), UVM_MEDIUM)
            end
        end
    endfunction

    virtual function void report_phase(uvm_phase phase);
        string result = (num_errors == 0) ? "** PASS **" : "** FAIL **";
        `uvm_info(get_type_name(), "*********** summary report ***********",
                  UVM_MEDIUM)
        `uvm_info(get_type_name(), $sformatf("Result    : %s", result),
                  UVM_MEDIUM)
        `uvm_info(get_type_name(), $sformatf("WRITE num : %d", num_write),
                  UVM_MEDIUM)
        `uvm_info(get_type_name(), $sformatf("READ  num : %d", num_read),
                  UVM_MEDIUM)
        `uvm_info(get_type_name(), $sformatf("NACK  num : %d", num_nack),
                  UVM_MEDIUM)
        `uvm_info(get_type_name(), $sformatf("error num : %d", num_errors),
                  UVM_MEDIUM)
        `uvm_info(get_type_name(), "**********************", UVM_MEDIUM)
    endfunction

endclass

`endif
