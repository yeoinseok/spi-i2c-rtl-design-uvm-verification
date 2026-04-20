`timescale 1ns / 1ps

module spi_slave (
    input logic clk,
    input logic reset,
    //SPI Port
    input logic cs_n,
    input logic sclk,
    input logic mosi,
    output logic miso,
    //external port
    input  logic [7:0] rx_data, //외부에서 입력받아서, master로 tx 할 데이터
    output logic [7:0] tx_data, //master에서 입력 받아서, 외부로 tx 할 데이터
    output logic spi_done,
    output logic spi_busy
);

    logic sclk_sync, cs_sync, mosi_sync;
    logic sclk_rise_edge, sclk_fall_edge;
    logic [7:0] mosi_data, miso_data;
    logic [3:0] bit_cnt;

    syncronizer_2ff #(
        .RESET_VAL(0)
    ) u_sclk_sync (
        .clk       (clk),
        .reset     (reset),
        .async_data(sclk),
        .sync_data (sclk_sync)
    );

    edge_detector u_edge_slck (
        .clk           (clk),
        .reset         (reset),
        .sclk_sync     (sclk_sync),
        .sclk_rise_edge(sclk_rise_edge),
        .sclk_fall_edge(sclk_fall_edge)
    );

    syncronizer_2ff #(
        .RESET_VAL(1)
    ) u_cs_sync (
        .clk       (clk),
        .reset     (reset),
        .async_data(cs_n),
        .sync_data (cs_sync)
    );
    syncronizer_2ff #(
        .RESET_VAL(0)
    ) u_mosi_sync (
        .clk       (clk),
        .reset     (reset),
        .async_data(mosi),
        .sync_data (mosi_sync)
    );

    typedef enum logic [1:0] {
        IDLE = 2'b00,
        DATA = 2'b01,
        STOP = 2'b10
    } spi_state_e;

    spi_state_e state;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            state     <= IDLE;
            bit_cnt   <= '0;
            miso      <= 1'bz;
            mosi_data <= '0;
            miso_data <= '0;
            spi_done  <= '0;
            spi_busy  <= '0;
        end else begin
            spi_done <= '0;
            case (state)
                IDLE: begin
                    miso      <= 1'bz;
                    miso_data <= rx_data;
                    bit_cnt   <= '0;
                    spi_done  <= '0;
                    spi_busy  <= '0;
                    if (!cs_sync) begin
                        state     <= DATA;
                        spi_busy  <= 1'b1;
                        miso      <= rx_data[7];
                        miso_data <= {rx_data[6:0], 1'b0};
                    end
                end
                DATA: begin
                    if (cs_sync) begin
                        if (bit_cnt == 8 || (bit_cnt == 7 && sclk_rise_edge)) begin
                            state <= STOP;
                        end else begin
                            state <= IDLE;  // 8bit 다 수신하지 않았는데 데이터가 올라간 경우
                        end
                    end else if (bit_cnt == 8) begin
                        state <= STOP;
                    end else if (!cs_sync) begin
                        if (bit_cnt < 8) begin
                            if (sclk_rise_edge) begin
                                mosi_data <= {mosi_data[6:0], mosi_sync};
                            end else if (sclk_fall_edge) begin
                                miso      <= miso_data[7];
                                miso_data <= {miso_data[6:0], 1'b0};
                                bit_cnt   <= bit_cnt + 1;
                            end
                        end
                    end
                end
                STOP: begin
                    spi_done <= '1;
                    spi_busy <= '0;
                    bit_cnt  <= '0;
                    tx_data  <= mosi_data;
                    state    <= IDLE;
                end
            endcase
        end
    end
endmodule

module syncronizer_2ff #(
    parameter bit RESET_VAL = 1'b0
) (
    input  logic clk,
    input  logic reset,
    input  logic async_data,
    output logic sync_data
);
    logic ff_1;
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            ff_1      <= RESET_VAL;
            sync_data <= RESET_VAL;
        end else begin
            ff_1      <= async_data;
            sync_data <= ff_1;
        end
    end
endmodule

module edge_detector (
    input  logic clk,
    input  logic reset,
    input  logic sclk_sync,
    output logic sclk_rise_edge,
    output logic sclk_fall_edge
);

    logic before_sclk;

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            before_sclk <= 1'b0;
        end else begin
            before_sclk <= sclk_sync;
        end
    end

    assign sclk_rise_edge = (before_sclk==0) && (sclk_sync==1) ? 1'b1 : 1'b0;
    assign sclk_fall_edge = (before_sclk==1) && (sclk_sync==0) ? 1'b1 : 1'b0;

endmodule
