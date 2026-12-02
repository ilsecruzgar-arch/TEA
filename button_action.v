//Final Version
///////////////////////////////////////////////////////////////
// Company: ITESO
// Engineer: Erendira Gamboa, Ilse Cruz
//
// Module Description: Generates control actions from button
// inputs and detects button press events.
//
///////////////////////////////////////////////////////////////
module button_action(
    input wire clk,
    input wire nxt_state_btn,
    input wire add_data_btn,
    output reg next_state,
    output reg add_data,
    output reg rst,
    output wire rst_n
);

reg nxt_state_btn_prev = 1'b1;
reg add_data_btn_prev = 1'b1;

assign rst_n = ~rst;

always @(posedge clk) begin
    nxt_state_btn_prev <= nxt_state_btn;
    add_data_btn_prev <= add_data_btn;
end

always @(*) begin
    next_state = 1'b0;
    add_data = 1'b0;
    rst = 1'b0;

    if (!nxt_state_btn && !add_data_btn) begin
        rst = 1'b1;
    end
    else if (!nxt_state_btn && nxt_state_btn_prev) begin
        next_state = 1'b1;
    end
    else if (!add_data_btn && add_data_btn_prev) begin
        add_data = 1'b1;
    end
end

endmodule

/*
module button_action(
    input wire nxt_state_btn,
    input wire add_data_btn,
    output reg next_state,
    output reg add_data,
    output reg rst,
    output wire rst_n
);

assign rst_n = ~rst;
always @(*) begin
    next_state = 1'b0;
    add_data = 1'b0;
    rst = 1'b0;

    if (!nxt_state_btn && !add_data_btn) begin
        next_state = 1'b0;
        add_data = 1'b0;
        rst = 1'b1;
    end
    else if (!nxt_state_btn) begin
        next_state = 1'b1;
        add_data = 1'b0;
        rst = 1'b0;
    end
    else if (!add_data_btn) begin
        next_state = 1'b0;
        add_data = 1'b1;
        rst = 1'b0;
    end
end
endmodule*/
