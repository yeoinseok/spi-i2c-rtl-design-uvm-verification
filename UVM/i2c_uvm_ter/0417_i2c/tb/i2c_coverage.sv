`ifndef I2C_COVERAGE_SV
`define I2C_COVERAGE_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "i2c_seq_item.sv"

class i2c_coverage extends uvm_subscriber #(i2c_seq_item);
    `uvm_component_utils(i2c_coverage)
    i2c_seq_item tx;

    covergroup i2c_cg;
        cp_op_type: coverpoint tx.op_type {
            bins write = {OP_WRITE}; bins read = {OP_READ};
        }

        cp_data: coverpoint tx.data {
            bins zero = {8'h00};
            bins all_ones = {8'hFF};
            bins low = {[8'h01 : 8'h7F]};
            bins high = {[8'h80 : 8'hFE]};
        }

        cp_ack: coverpoint tx.ack_out {bins ack = {1'b0}; bins nack = {1'b1};}

        cp_addr: coverpoint tx.slave_addr {
            bins match = {7'h12}; bins mismatch = default;
        }

        cx_op_data: cross cp_op_type, cp_data;
        cx_op_ack: cross cp_op_type, cp_ack{
            // Read+ACK은 Single-byte Read 구조상 발생 불가 버스터 read x
            ignore_bins read_ack_unreachable =
            binsof(cp_op_type) intersect {OP_READ} &&
            binsof(cp_ack)     intersect {
                1'b0
            };
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        i2c_cg = new();
    endfunction

    function void write(i2c_seq_item t);
        this.tx = t;
        `uvm_info("COV_CHECK", $sformatf("Incoming TX: %s", t.convert2string()),
                  UVM_DEBUG)
        i2c_cg.sample();
    endfunction

    virtual function void report_phase(uvm_phase phase);
        `uvm_info(get_type_name(), "======= I2C Coverage Summary =======",
                  UVM_LOW)
        `uvm_info(get_type_name(), $sformatf(
                  " Overall           : %.1f%%", i2c_cg.get_coverage()),
                  UVM_LOW)
        `uvm_info(
            get_type_name(), $sformatf(
            " op_type           : %.1f%%", i2c_cg.cp_op_type.get_coverage()),
            UVM_LOW)
        `uvm_info(get_type_name(), $sformatf(
                  " data              : %.1f%%", i2c_cg.cp_data.get_coverage()),
                  UVM_LOW)
        `uvm_info(get_type_name(), $sformatf(
                  " ack               : %.1f%%", i2c_cg.cp_ack.get_coverage()),
                  UVM_LOW)
        `uvm_info(get_type_name(), $sformatf(
                  " addr              : %.1f%%", i2c_cg.cp_addr.get_coverage()),
                  UVM_LOW)
        `uvm_info(
            get_type_name(), $sformatf(
            " cross(op, data)   : %.1f%%", i2c_cg.cx_op_data.get_coverage()),
            UVM_LOW)
        `uvm_info(get_type_name(), $sformatf(
                  " cross(op, ack)    : %.1f%%", i2c_cg.cx_op_ack.get_coverage()
                  ), UVM_LOW)
        `uvm_info(get_type_name(), "====================================\n",
                  UVM_LOW)
    endfunction

endclass

`endif
