//Final Version
///////////////////////////////////////////////////////////////
// Company: ITESO
// Engineer: Erendira Gamboa, Ilse Cruz
//
// Module Description: Top-level module that integrates the
// TEA encryption, decryption, control, and display modules.
//
///////////////////////////////////////////////////////////////
module tea_top #(
    parameter N = 16,
    parameter DATA_WIDTH = 8,
    parameter NUM_CYCLES = 32,
    parameter STATE_WIDTH = 4
)(
    input wire clk,
    input wire rst_btn,
    input wire add_data_btn,
    input wire [3:0] addr_plaintext,
    input wire [3:0] addr_key,
    input wire error_in,
    input wire display_select,

    output wire [4*N-1:0] data_out,
    output wire data_ready,
    output wire [2*N-1:0] plaintext,
    output wire [4*N-1:0] key,
    output wire [6:0] seg_A,
    output wire [6:0] seg_B,
    output wire [6:0] seg_C,
    output wire [6:0] seg_D,
    output wire [6:0] seg_E,
    output wire [6:0] seg_F,
    output wire [3:0] state,
    output wire error,
    output wire OK, 
    output wire decrypt,
    output wire encrypt,
    output wire busy,
    output wire ready
);

wire out_debouncer_nxt_btn;
wire out_debouncer_add_data_btn;

wire next_state;
wire add_data;
wire rst;
wire rst_n;

wire load_data;
wire load_ciphertext;
wire load_decrypted;
wire compare_enable;
wire system_busy;

wire [2*N-1:0] plaintext_selected;
wire [4*N-1:0] key_selected;
wire [3:0] seg_A_data, seg_B_data, seg_C_data, seg_D_data, seg_E_data, seg_F_data;



//comparador
wire equal_flag;
wire error_flag;
wire compare_done;


//decrypy
wire [2*N-1:0] decrypted_text;
wire decrypt_busy;
wire decrypt_done;
wire start_decrypt;

//encrypt
wire [2*N-1:0] ciphertext;
wire encrypt_busy;
wire encrypt_done;
wire start_encrypt;
//dato para inyectar error


//data register
wire [2*N-1:0] ciphertext_stored;
wire [2*N-1:0] decrypted_stored;

assign error = error_flag;
assign OK = equal_flag;
assign decrypt = (state >= 4'd10);
assign encrypt = (state >= 4'd6);
assign busy = system_busy;
assign ready = data_ready;
//assign FSM_State = (state == 4'd12);

//INSTANCIAS A MODULOS SECUNDARIOS
button_conditioner nxt_state_btn_inst(
    .clk(clk),
    .rst_n(1'b1),
    .button_in(rst_btn),
    .button_out(out_debouncer_nxt_btn)
);

button_conditioner add_data_btn_inst(
    .clk(clk),
    .rst_n(1'b1),
    .button_in(add_data_btn),
    .button_out(out_debouncer_add_data_btn)
);

button_action BUTTON_ACTION (
    .clk(clk),
    .nxt_state_btn(out_debouncer_nxt_btn),
    .add_data_btn(out_debouncer_add_data_btn),
    .next_state(next_state),
    .add_data(add_data),
    .rst(rst),
    .rst_n(rst_n)
);

rom_for_key #(
    .N(N),
    .DATA_WIDTH(4*N),
    .ADDR_WIDTH(4)
) ROM_KEY (
    .clk(clk),
    .addr_key(addr_key),
    .key_selected(key_selected)
);

rom_for_plaintext #(
    .N(N),
    .DATA_WIDTH(2*N),
    .ADDR_WIDTH(4)
) ROM_PLAINTEXT (
    .clk(clk),
    .addr_plaintext(addr_plaintext),
    .plaintext_selected(plaintext_selected)
);

input_manager #(
    .N(N)
) INPUT_MANAGER (
    .clk(clk),
    .rst_n(rst_n),
    //.data_or_key(data_or_key),
    .add_byte(add_data),
    .load_enable(load_data),
    .plaintext_in(plaintext_selected),
    .key_in(key_selected),
    .plaintext(plaintext),
    .key(key),
    .data_ready(data_ready)
);

fsm_controller #(
    .STATE_WIDTH(STATE_WIDTH)
) FSM_CONTROLLER (
    .clk(clk),
    .rst(rst),
    .next_state_button(next_state),
    .data_ready(data_ready),
    .encrypt_busy(encrypt_busy),
    .encrypt_done(encrypt_done),
    .decrypt_busy(decrypt_busy),
    .decrypt_done(decrypt_done),
    .start_encrypt(start_encrypt),
    .start_decrypt(start_decrypt),
    .load_data(load_data),
    .load_ciphertext(load_ciphertext),
    .load_decrypted(load_decrypted),
    .compare_enable(compare_enable),
    .system_busy(system_busy),
    .state(state)
);

tea_decrypt #(
    .N(N),
    .NUM_CYCLES(NUM_CYCLES)
) TEA_DECRYPT (
    .clk(clk),
    .rst(rst),
    .start_decrypt(start_decrypt),
    .ciphertext(ciphertext_stored ^ {{(2*N-1){1'b0}}, error_in}),
    .key_reg(key),
    .decrypted_text(decrypted_text),
    .decrypt_busy(decrypt_busy),
    .decrypt_done(decrypt_done)
);

tea_encrypt #(
    .N(N),
    .NUM_CYCLES(NUM_CYCLES)
) TEA_ENCRYPT (
    .clk(clk),
    .rst(rst),
    .start_encrypt(start_encrypt),
    .plaintext(plaintext),
    .key(key),
    .ciphertext(ciphertext),
    .encrypt_busy(encrypt_busy),
    .encrypt_done(encrypt_done)
);

data_registers #(
    .N(N),
    .DATA_WIDTH(DATA_WIDTH)
) DATA_REGISTERS (
    .clk(clk),
    .rst_n(rst_n),
    .ciphertext_in(ciphertext),
    .decrypted_in(decrypted_text),
    .load_ciphertext(load_ciphertext),
    .load_decrypted(load_decrypted),
    .ciphertext_out(ciphertext_stored),
    .decrypted_out(decrypted_stored)
);

display_controller #(
    .N(N)
) DISPLAY_CONTROLLER (
    .clk(clk),
    .rst_n(rst_n),
    .display_select(display_select),
    .error(error_flag),
    .plaintext(plaintext),
    .key(key),
    .ciphertext_stored(ciphertext_stored),
    .decrypted_stored(decrypted_stored),
    .state(state),
    .data_out(data_out)
);


comparator #(
    .N(N),
    .DATA_WIDTH(DATA_WIDTH)
) COMPARATOR (
    .clk(clk),
    .rst_n(rst_n),
    .plaintext(plaintext),
    .decrypted_text(decrypted_stored),
    .compare_enable(compare_enable),
    .equal_flag(equal_flag),
    .error_flag(error_flag),
    .compare_done(compare_done)
);
 

hex_decoder HEX_DECODER0 (
    .data(data_out[3:0]),
    .seg(seg_A)
);

hex_decoder HEX_DECODER1 (
    .data(data_out[7:4]),
    .seg(seg_B)
);

hex_decoder HEX_DECODER2 (
    .data(data_out[11:8]),
    .seg(seg_C)
);

hex_decoder HEX_DECODER3 (
    .data(data_out[15:12]),
    .seg(seg_D)
);

hex_decoder HEX_DECODER4 (
    .data(data_out[19:16]),
    .seg(seg_E)
);

hex_decoder HEX_DECODER5 (
    .data(data_out[23:20]),
    .seg(seg_F)
);

endmodule
