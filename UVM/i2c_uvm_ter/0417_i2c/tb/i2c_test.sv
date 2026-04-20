`ifndef I2C_TEST_SV
`define I2C_TEST_SV

`include "uvm_macros.svh"
import uvm_pkg::*;

class i2c_base_test extends uvm_test;
    `uvm_component_utils(i2c_base_test)
    i2c_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = i2c_env::type_id::create("env", this);
    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
        `uvm_info(get_type_name(), "======= UVM 계층 구조 ======",
                  UVM_MEDIUM)
        uvm_top.print_topology();
    endfunction

    virtual task run_phase(uvm_phase phase);
    endtask

    virtual function void report_phase(uvm_phase phase);
    endfunction

endclass


// ─── 1차. Basic Test (RTL 살아있는지) ──────────────────
class i2c_basic_test extends i2c_base_test;
    `uvm_component_utils(i2c_basic_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
        i2c_basic_seq seq;
        phase.raise_objection(this);
        seq = i2c_basic_seq::type_id::create("seq");
        seq.num_loop = 50;
        seq.start(env.agt.sqr);
        #5ms;
        phase.drop_objection(this);
    endtask
endclass


// ─── 2차. Write/Read Test (모드 전환) ────────────────────
class i2c_write_read_test extends i2c_base_test;
    `uvm_component_utils(i2c_write_read_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
        i2c_write_read_seq seq;
        phase.raise_objection(this);
        seq = i2c_write_read_seq::type_id::create("seq");
        seq.num_loop = 100;
        seq.start(env.agt.sqr);
        #5ms;
        phase.drop_objection(this);
    endtask
endclass


// ─── 3차. Random Test (메인, 커버리지 주력) ────────────
class i2c_rand_test extends i2c_base_test;
    `uvm_component_utils(i2c_rand_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
        i2c_rand_seq seq;
        phase.raise_objection(this);
        seq = i2c_rand_seq::type_id::create("seq");
        seq.num_loop = 500;
        seq.start(env.agt.sqr);
        #5ms;
        phase.drop_objection(this);
    endtask
endclass


// ─── 4차. Directed Test (코너케이스 + 랜덤 보충) ───────
class i2c_directed_test extends i2c_base_test;
    `uvm_component_utils(i2c_directed_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
        i2c_directed_seq dir_seq;
        i2c_rand_seq     rand_seq;

        phase.raise_objection(this);

        // 1. 코너케이스 먼저
        dir_seq = i2c_directed_seq::type_id::create("dir_seq");
        dir_seq.start(env.agt.sqr);

        // // 2. 랜덤으로 보충
        rand_seq = i2c_rand_seq::type_id::create("rand_seq");
        rand_seq.num_loop = 500;
        rand_seq.start(env.agt.sqr);

        #5ms;
        phase.drop_objection(this);
    endtask
endclass

`endif
