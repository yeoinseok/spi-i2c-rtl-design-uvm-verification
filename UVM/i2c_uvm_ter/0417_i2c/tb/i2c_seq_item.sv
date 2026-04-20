`ifndef I2C_SEQ_ITEM_SV
`define I2C_SEQ_ITEM_SV

`include "uvm_macros.svh"
import uvm_pkg::*;

typedef enum bit {
    OP_WRITE = 1'b0,
    OP_READ  = 1'b1
} i2c_op_e;

class i2c_seq_item extends uvm_sequence_item;

    rand i2c_op_e       op_type;
    rand logic    [6:0] slave_addr;
    rand logic    [7:0] data;
    rand bit            ack_val;

    logic         [7:0] m_rx_data;
    logic         [7:0] s_rx_data;
    logic               ack_out;
    logic               rx_done;
    logic               done;

    constraint c_addr {soft slave_addr == 7'h12;}
    constraint c_ack {soft ack_val == 1'b1;}

    `uvm_object_utils_begin(i2c_seq_item)
        `uvm_field_enum(i2c_op_e, op_type, UVM_ALL_ON)
        `uvm_field_int(slave_addr, UVM_ALL_ON)
        `uvm_field_int(data, UVM_ALL_ON)
        `uvm_field_int(ack_val, UVM_ALL_ON)
        `uvm_field_int(m_rx_data, UVM_ALL_ON)
        `uvm_field_int(s_rx_data, UVM_ALL_ON)
        `uvm_field_int(ack_out, UVM_ALL_ON)
        `uvm_field_int(rx_done, UVM_ALL_ON)
        `uvm_field_int(done, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "i2c_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf(
            "%s addr=0x%02h data=0x%02h ack_val=%b m_rx=0x%02h s_rx=0x%02h",
            op_type.name(),
            slave_addr,
            data,
            ack_val,
            m_rx_data,
            s_rx_data
        );
    endfunction

endclass

`endif
