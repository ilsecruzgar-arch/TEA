//Final Version
///////////////////////////////////////////////////////////////
// Company: ITESO
// Engineer: Erendira Gamboa, Ilse Cruz
//
// Module Description: Selects the information displayed
// according to the current system state.
//
///////////////////////////////////////////////////////////////
module display_controller #(
    parameter N = 16
)(
    input wire clk,
    input wire rst_n,
    input wire display_select,
    input wire error,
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

            4'd10, 4'd11: begin
                if (!display_select)
                    data_out <= {{2*N{1'b0}}, decrypted_stored};
                else
                    data_out <= {{2*N{1'b0}}, ciphertext_stored};
            end

            4'd12: begin
                if (error) begin
                    if (!display_select)
                        data_out <= {{2*N{1'b0}}, plaintext};
                    else
                        data_out <= {{2*N{1'b0}}, decrypted_stored};
                end
                else begin
                    if (!display_select)
                        data_out <= {{2*N{1'b0}}, plaintext};
                    else
                        data_out <= {{2*N{1'b0}}, decrypted_stored};
                end
            end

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
