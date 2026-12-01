
module display_controller #(
    parameter N = 16
)(
    input wire clk,
    input wire rst_n,
    input wire display_select,
    input wire [2*N-1:0] plaintext,
    input wire [4*N-1:0] key,
    input wire [2*N-1:0] ciphertext_stored,
    input wire [2*N-1:0] decrypted_stored,
    input wire [3:0] state,
    output reg [4*N-1:0] data_out
);

always @(posedge clk) begin
    if (!rst_n) begin
        data_out <= {4*N{1'b0}};
    end
    else begin
        case (state)
            4'd6, 4'd7, 4'd8, 4'd9:
                data_out <= {{2*N{1'b0}}, ciphertext_stored};

            4'd10, 4'd11, 4'd12:
                data_out <= {{2*N{1'b0}}, decrypted_stored};

            default: begin
                if (display_select)
                    data_out <= {{2*N{1'b0}}, plaintext};
                else
                    data_out <= key;
            end
        endcase
    end
end

endmodule
