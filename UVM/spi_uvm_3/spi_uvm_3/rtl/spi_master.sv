`timescale 1ns / 1ps

module spi_master (
    input  logic       clk,
    input  logic       reset,
    input  logic       cpol,     //idle 0: low, 1:high
    input  logic       cpha,     //first sampling, 0:first
    input  logic [7:0] clk_div,
    input  logic       start,
    input  logic [7:0] tx_data,
    output logic [7:0] rx_data,
    output logic       done,
    output logic       busy,
    output logic       cs_n,
    output logic       sclk,
    output logic       mosi,
    input  logic       miso
);

    typedef enum logic [1:0] {
        IDLE  = 2'b00,
        START,
        DATA,
        STOP
    } spi_state_e;

    spi_state_e       state;
    logic       [7:0] div_cnt;
    logic             half_tick;
    logic       [7:0] tx_shift_reg;
    logic       [7:0] rx_shift_reg;
    logic       [2:0] bit_cnt;
    logic             step;

    //syncronizer_2ff #(
    //    .RESET_VAL(0)
    //) u_mosi_sync (
    //    .clk       (clk),
    //    .reset     (reset),
    //    .async_data(miso),
    //    .sync_data (miso)
    //);

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            div_cnt   <= '0;
            half_tick <= '0;
        end else begin
            if (state == DATA) begin
                if (div_cnt == clk_div) begin
                    div_cnt   <= 0;
                    half_tick <= 1'b1;
                end else begin
                    div_cnt   <= div_cnt + 1;
                    half_tick <= 1'b0;
                end
            end
        end
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            state        <= IDLE;
            mosi         <= 1'b1;
            cs_n         <= 1'b1;
            busy         <= 1'b0;
            done         <= 1'b0;
            tx_shift_reg <= '0;
            rx_shift_reg <= '0;
            bit_cnt      <= '0;
            step         <= 1'b0;
            rx_data      <= '0;
            sclk         <= cpol;
        end else begin
            done <= 1'b0;
            case (state)
                IDLE: begin
                    mosi <= 1'b1;
                    cs_n <= 1'b1;
                    sclk <= cpol;
                    if (start) begin
                        tx_shift_reg <= tx_data;
                        bit_cnt      <= '0;
                        step         <= 1'b0;
                        busy         <= 1'b1;
                        cs_n         <= 1'b0;
                        state        <= START;
                    end
                end
                START: begin
                    if (!cpha) begin
                        mosi         <= tx_shift_reg[7];
                        tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                    end
                    state <= DATA;
                end
                DATA: begin
                    if (half_tick) begin
                        sclk <= ~sclk;
                        if (step == 0) begin  //수신 구간
                            step <= 1'b1;
                            if (!cpha) begin
                                rx_shift_reg <= {rx_shift_reg[6:0], miso};
                            end else begin
                                mosi         <= tx_shift_reg[7];
                                tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                            end
                        end else begin  //송신 구간
                            step <= 1'b0;
                            if (!cpha) begin
                                if (bit_cnt < 7) begin
                                    mosi         <= tx_shift_reg[7];
                                    tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                                end
                            end else begin
                                rx_shift_reg <= {rx_shift_reg[6:0], miso};
                            end
                            if (bit_cnt == 7) begin
                                state <= STOP;
                                if (!cpha) begin
                                    rx_data <= rx_shift_reg;
                                end else begin
                                    rx_data <= {rx_shift_reg[6:0], miso};
                                    //rx_data <= rx_shift_reg;
                                end
                            end else begin
                                bit_cnt <= bit_cnt + 1;
                            end
                        end
                    end
                end
                STOP: begin
                    sclk  <= 1'b0;
                    //cs_n  <= 1'b1;
                    done  <= 1'b1;
                    busy  <= 1'b0;
                    mosi  <= 1'b1;
                    state <= IDLE;
                end
                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

endmodule

//module syncronizer_2ff #(
//    parameter bit RESET_VAL = 1'b0
//) (
//    input  logic clk,
//    input  logic reset,
//    input  logic async_data,
//    output logic sync_data
//);
//    logic ff_1;
//    always_ff @(posedge clk or posedge reset) begin
//        if (reset) begin
//            ff_1      <= RESET_VAL;
//            sync_data <= RESET_VAL;
//        end else begin
//            ff_1      <= async_data;
//            sync_data <= ff_1;
//        end
//    end
//endmodule
