/** kernel matrix
    $$\\begin{bmatrix}
    1 & 2 & 1 \\
    2 & 4 & 2 \\
    1 & 2 & 1
    \\end{bmatrix}
    $$
    $$
*/


function Gaussian_kernel;//3x3 kernel
    input [7:0] p00, p01, p02;
    input [7:0] p10, p11, p12;
    input [7:0] p20, p21, p22;

    begin
        Gaussian_kernel = (
            p00         + (p10<<1)  + p12 +
            (p10<<1)    + (p11<<2)  + (p12<<1) +
            p20         + (p21<<1)  + p22
        ) >> 4;
    end
    
endfunction




                // GB_LOAD_PROCCESS_LINE: begin
                //     if(col_index<COL) begin
                //         current_line[col_index] <= in_RAM[row_index*COL + col_index];
                //         col_index <= col_index +1;
                //     end else begin
                //         col_index <= 0;
                //         GB_state <= GB_LOAD_LINE0;
                //     end
                // end

                // GB_LOAD_LINE0: begin
                //     if(col_index<COL) begin
                //         if(row_index == 0) begin
                //             line0_buffer[col_index] <= 0;
                //         end else begin
                //             line0_buffer[col_index] <= in_RAM[(row_index-1)*COL + col_index];
                //         end
                //         col_index <= col_index +1;
                //     end else begin
                //         col_index <= 0;
                //         GB_state <= GB_LOAD_LINE1;
                //     end
                // end

                // GB_LOAD_LINE1: begin
                //     if(col_index<COL) begin
                //         if(row_index == 0 || row_index == col_index-1) begin
                //             line1_buffer[col_index] <= 0;
                //         end else begin
                //             line1_buffer[col_index] <= in_RAM[(row_index+1)*COL + col_index];
                //         end
                //         col_index <= col_index +1;
                //     end else begin
                //         col_index <= 0;
                //         GB_state <= GB_PROCESS;
                //     end
                // end
