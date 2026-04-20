`ifndef SPI_SEQUENCE_SV
`define SPI_SEQUENCE_SV

class spi_base_sequence extends uvm_sequence #(spi_sequence_item);
    `uvm_object_utils(spi_base_sequence)

    function new(string name = "spi_base_sequence");
        super.new(name);
    endfunction  //new()

    virtual task body();
    endtask  //body

    virtual task basic(bit i_cpol = 0, bit i_cpha = 0, bit [7:0] i_clk_div = 4,
                       bit [7:0] i_m_tx_data = 0, bit [7:0] i_s_tx_data = 0,
                       bit i_flag_cpol = 0, bit i_flag_cpha = 0,
                       bit i_flag_clk_div = 0, bit i_flag_data = 0);

        spi_sequence_item item;
        item = spi_sequence_item::type_id::create("item");

        start_item(item);
        if (!item.randomize() with {
                if (!i_flag_cpol) {cpol == i_cpol;}
                if (!i_flag_cpha) {cpha == i_cpha;}
                if (!i_flag_clk_div) {clk_div == i_clk_div;}
                if (!i_flag_data) {
                    m_tx_data == i_m_tx_data;
                    s_tx_data == i_s_tx_data;
                }
            }) begin
            `uvm_fatal(get_type_name(), $sformatf("Randomize Fail!"))
        end
        `uvm_info(get_type_name(), $sformatf(
                  "mode0 start item! m_tx_data = %0d, s_tx_data = %0d",
                  item.m_tx_data,
                  item.s_tx_data
                  ), UVM_MEDIUM);
        finish_item(item);
        `uvm_info(get_type_name(), $sformatf(
                  "mode0 finish item! m_tx_data = %0d, s_tx_data = %0d",
                  item.m_tx_data,
                  item.s_tx_data
                  ), UVM_MEDIUM);
        get_response(item);

    endtask  //mode0_rand

endclass  //component

class mode0_sequence extends spi_base_sequence;
    `uvm_object_utils(mode0_sequence)

    // 1. 모든 조합의 수 계산: clk_div 구간(3개) * 데이터(256개) = 768
    //clk_div(3~16, 총 14개) * 데이터(256) = 3584개
    int num_loop = 3700;

    // 2. 조합을 생성하기 위한 헬퍼 구조체 또는 큐
    typedef struct {
        rand bit [4:0] div;
        rand bit [7:0] data;
    } comb_s;

    comb_s comb_list[$];  // 조합을 담을 큐

    function new(string name = "mode0_sequence");
        super.new(name);
        // 3. 빌드 단계에서 모든 가능한 조합을 미리 큐에 넣음
        for (int d = 3; d <= 16; d++) begin
            for (int v = 0; v <= 255; v++) begin
                comb_s tmp;
                tmp.div  = d;
                tmp.data = v;
                comb_list.push_back(tmp);
            end
        end
        // 4. 큐를 무작위로 섞음 (Shuffle)
        comb_list.shuffle();
    endfunction

    virtual task body();
        `uvm_info(get_type_name(), $sformatf("Cross Test Start: %0d cases",
                                             comb_list.size()), UVM_LOW)

        // 5. 섞인 리스트에서 하나씩 꺼내서 실행
        for (int i = 0; i < num_loop && comb_list.size(); i++) begin
            comb_s target = comb_list.pop_front();

            basic(.i_cpol(0), .i_cpha(0), .i_flag_clk_div(1),
                  .i_clk_div(target.div), // 직접 clk_div를 지정해줘야 함
                  .i_m_tx_data(target.data),
                  .i_s_tx_data($urandom_range(0, 255)));
        end
    endtask
endclass

//class mode0_sequence extends spi_base_sequence;
//    `uvm_object_utils(mode0_sequence)
//
//    // 0~255까지 중복 없이 다 보려면 정확히 256번 루프.
//    int num_loop = 1000;
//
//    // randc 키워드를 사용하여 중복 없는 순환 난수 선언.
//    randc bit [7:0] randc_m_tx_data;
//    randc bit [7:0] randc_s_tx_data;
//
//    function new(string name = "mode0_sequence");
//        super.new(name);
//    endfunction  //new()
//
//    virtual task body();
//        `uvm_info(get_type_name(), "mode0 data set start", UVM_LOW)
//        for (int i = 0; i < num_loop; i++) begin
//            // 1. 매 루프마다 시퀀스 내의 randc 변수들을 새롭게 랜덤화 (중복 없이 섞인 카드 뽑기)
//            if (!this.randomize()) begin
//                `uvm_error(get_type_name(), "Randomization failed!")
//            end
//
//            // 2. 뽑아낸 값을 basic 태스크에 전달
//            basic(.i_cpol(0), .i_cpha(0), .i_flag_clk_div(1),
//                  .i_m_tx_data(randc_m_tx_data), .i_s_tx_data(randc_s_tx_data));
//        end
//    endtask  //body
//
//endclass  //mode0_sequence extends spi_base_sequence

`endif
