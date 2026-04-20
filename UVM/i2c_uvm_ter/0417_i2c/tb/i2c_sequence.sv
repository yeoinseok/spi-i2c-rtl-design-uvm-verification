`ifndef I2C_SEQUENCE_SV
`define I2C_SEQUENCE_SV

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "i2c_seq_item.sv"

// ==========================================================================
//  Base Sequence
// ==========================================================================
class i2c_base_seq extends uvm_sequence #(i2c_seq_item);
    `uvm_object_utils(i2c_base_seq)

    function new(string name = "i2c_base_seq");
        super.new(name);
    endfunction

    // 공통 트랜잭션 생성 task
    task do_xfer(i2c_op_e op, bit [6:0] addr, bit [7:0] data);
        i2c_seq_item item;
        item = i2c_seq_item::type_id::create("item");
        start_item(item);
        if (!item.randomize() with {
                op_type == op;
                slave_addr == addr;
                data == data;
            })
            `uvm_fatal(get_type_name(), "do_xfer() Randomize() fail!")
        finish_item(item);
        `uvm_info(get_type_name(),
                  $sformatf("do_xfer() %s 완료 : addr=0x%02h, data=0x%02h",
                            op.name(), addr, data), UVM_MEDIUM)
    endtask

    virtual task body();
    endtask

endclass


// ==========================================================================
//  1차. Basic Sequence - WRITE만 반복 (기본 동작 확인)
// ==========================================================================
class i2c_basic_seq extends i2c_base_seq;
    `uvm_object_utils(i2c_basic_seq)
    int num_loop = 0;
    bit [7:0] data;

    function new(string name = "i2c_basic_seq");
        super.new(name);
    endfunction

    virtual task body();
        for (int i = 0; i < num_loop; i++) begin
            data = i % 256;
            do_xfer(OP_WRITE, 7'h12, data);
        end
    endtask
endclass


// ==========================================================================
//  2차. Write/Read Sequence - WRITE ↔ READ 교대 (모드 전환 검증)
// ==========================================================================
class i2c_write_read_seq extends i2c_base_seq;
    `uvm_object_utils(i2c_write_read_seq)
    int num_loop = 0;
    i2c_op_e op;
    bit [7:0] data;

    function new(string name = "i2c_write_read_seq");
        super.new(name);
    endfunction

    virtual task body();
        for (int i = 0; i < num_loop; i++) begin
            op   = (i % 2 == 0) ? OP_WRITE : OP_READ;
            data = $urandom();
            do_xfer(op, 7'h12, data);
        end
    endtask
endclass


// ==========================================================================
//  3차. Random Sequence - 완전 랜덤 (커버리지 주력)
// ==========================================================================
class i2c_rand_seq extends i2c_base_seq;
    `uvm_object_utils(i2c_rand_seq)
    int num_loop = 0;

    function new(string name = "i2c_rand_seq");
        super.new(name);
    endfunction

    virtual task body();
        repeat (num_loop) begin
            i2c_seq_item item = i2c_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize()) begin
                `uvm_fatal(get_type_name(), "Randomize() Fail!")
            end
            finish_item(item);
        end
    endtask
endclass


// ==========================================================================
//  4차. Directed Sequence - 코너케이스 강제 (커버리지 리포트 보고 채울 것)
// ==========================================================================
// class i2c_directed_seq extends i2c_base_seq;
//     `uvm_object_utils(i2c_directed_seq)

//     function new(string name = "i2c_directed_seq");
//         super.new(name);
//     endfunction

//     virtual task body();
//         // TODO: 3차 rand_test 돌린 후 커버리지 구멍 확인하고 채우기
//         // 예시:
//         //   do_xfer(OP_WRITE, 7'h12, 8'h00);   // zero bin
//         //   do_xfer(OP_READ,  7'h12, 8'hFF);   // ones bin
//         //   ...
//     endtask
// endclass



class i2c_directed_seq extends i2c_base_seq;
    `uvm_object_utils(i2c_directed_seq)

    function new(string name = "i2c_directed_seq");
        super.new(name);
    endfunction

    virtual task body();
        i2c_seq_item item;

        // ─── 1) Write + NACK : 존재하지 않는 슬레이브 주소 공략 ────────────
        // 슬레이브 주소가 7'h12라면, 가장 먼 주소인 7'h7F를 쏴서 NACK을 유도합니다.
        repeat (5) begin
            item = i2c_seq_item::type_id::create("w_nack");
            start_item(item);
            if (!item.randomize() with {
                    op_type == OP_WRITE;
                    slave_addr == 7'h7F;  // 확실히 틀린 주소 -> Slave NACK 발생
                })
                `uvm_fatal(get_type_name(), "w_nack randomize fail")
            finish_item(item);
        end

        // ─── 2) Read + ACK : 마스터가 "더 읽겠다"고 신호 보내기 ──────────
        // 보통 연속 읽기(Burst Read)의 첫 번째 바이트에서 발생합니다. 
        // 드라이버가 ack_val을 지원한다면 아래와 같이 0을 주입합니다.
        repeat (5) begin
            item = i2c_seq_item::type_id::create("r_ack");
            start_item(item);
            if (!item.randomize() with {
                    op_type == OP_READ;
                    slave_addr == 7'h12;
                    ack_val    == 1'b0;   // Master ACK (0: 계속 읽음, 1: 그만 읽음)
                })
                `uvm_fatal(get_type_name(), "r_ack randomize fail")
            finish_item(item);
        end

        // ─── 3) Read + zero : 슬레이브에 0을 심고 읽기 ──────────────
        // 단순히 0을 읽으라고 시키는 게 아니라, 0을 먼저 쓰고 나서 읽어야 데이터 빈이 찹니다.
        repeat (5) begin
            // STEP A: 0x00 데이터 먼저 쓰기 (Preparation)
            item = i2c_seq_item::type_id::create("r_zero_prep");
            start_item(item);
            void'(item.randomize() with {
                op_type == OP_WRITE;
                slave_addr == 7'h12;
                data == 8'h00;  // 0을 미리 저장
            });
            finish_item(item);

            // STEP B: 방금 쓴 0x00 다시 읽기 (Hit!)
            item = i2c_seq_item::type_id::create("r_zero_hit");
            start_item(item);
            void'(item.randomize() with {
                op_type == OP_READ;
                slave_addr == 7'h12;
            });
            finish_item(item);
        end

        item = i2c_seq_item::type_id::create("read_all_zeros");
        start_item(item);
        void'(item.randomize() with {
            op_type == OP_READ;
            slave_addr == 7'h12;
            data == 8'h00;  // 슬레이브가 뱉어낼 값 0x00 장전!
            ack_val == 1'b0;
        });
        finish_item(item);

        // 4-2. READ ALL ONES (0xFF) 강제 히트
        repeat (5) begin
            item = i2c_seq_item::type_id::create("read_all_ones");
            start_item(item);
            void'(item.randomize() with {
                op_type == OP_READ;
                slave_addr == 7'h12;
                data == 8'hFF;  // 슬레이브가 뱉어낼 값 0xFF 장전!
                ack_val == 1'b0;
            });
            finish_item(item);
        end

        // 4-3. WRITE ALL ONES (0xFF) 강제 히트
        item = i2c_seq_item::type_id::create("write_all_ones");
        start_item(item);
        void'(item.randomize() with {
            op_type == OP_WRITE;
            slave_addr == 7'h12;
            data == 8'hFF;
        });
        finish_item(item);



    endtask
endclass

`endif
