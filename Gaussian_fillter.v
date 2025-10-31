`include "Gaussian_kernel.v"

module Gaussian_fillter#(
    parameter   KERNEL_SIZE = 3,
                SIZE = 36960,
                ROW = 168,
                COL = 220
) (
    input           clk,
    input           rst_n,
    input           i_write_en,


);

    // UART signal
    reg rx_done;
    reg rx_1_byte;

    // define MEM to store input/output
    reg [7:0]   in_RAM    [0: SIZE-1];
    reg [7:0]   out_RAM   [0: SIZE-1];

    // define state res
    reg [2:0]   GB_state;

    localparam  GB_IDLE                 = 3'b000,
                GB_LOAD_LINE0           = 3'b000,
                GB_LOAD_LINE1           = 3'b000,
                GB_LOAD_PROCCESS_LINE   = 3'b000,
                GB_PROCESS              = 3'b000,
                GB_STORE_LINE           = 3'b000,
                GB_DONE                 = 3'b110,
                RX_IDE                  = 2'b00,
                RX_READING              = 2'b01,
                RX_DONE                 = 2'b10;
                


    // define line buffer
        /*
            1 2 1 <- line 0
            2 4 2 <- current process line
            1 2 1 <- line 1
        */
    reg [7:0]   line0_buffer    [0: COL-1];
    reg [7:0]   current_line    [0: COL-1];
    reg [7:0]   line1_buffer    [0: COL-1];

    // row index: index of line that processing
    reg [$log2(ROW):0]  row_index;

    // column index: index of column that processing
    reg [$log2(COL):0]  col_index;


    // 3x3 kernel reg
    input [7:0] p00, p01, p02;
    input [7:0] p10, p11, p12;
    input [7:0] p20, p21, p22;


    // UART RICIVE DATA
    reg [1:0]   RX_state;
    reg         is_old_data = 0;
    
    always @(posedge clk) begin
        if(rst_n) begin

            case (RX_state) 

                RX_IDE: begin
                    if(i_write_en)
                        RX_state <= RX_READING;
                    else
                        RX_state <= RX_IDE;

                    rx_done <= 1'b0;
                end

                RX_READING: begin
                    
                end
                
                RX_DONE: begin
                    
                end

                default: 
                    RX_state <= RX_IDE;
            endcase
            
        end else begin
            RX_state <= RX_IDE;
        end
    end

    //-----------------GAUSSIAN FSM-----------------
    always @(posedge clk) begin
        if(rst_n) begin

            case (GB_state) 

                GB_IDLE: begin
                    GB_state    <= (rx_done)?GB_PROCESS:GB_IDLE;
                    row_index   <= 0;
                    col_index   <= 0;
                end

                GB_PROCESS: begin
                    if(col_index==0) begin

                        if(row_index==0) begin //top left of image

                            {p00, p01, p02} <= {0,   0,                                      0};
                            {p10, p11, p12} <= {0,   in_RAM[row_index*COL + col_index],      in_RAM[row_index*COL + col_index +1]};
                            {p20, p21, p22} <= {0,   in_RAM[(row_index+1)*COL + col_index],  in_RAM[(row_index+1)*COL + col_index +1 ]};

                        end else if(row_index>=ROW-1) begin //bottom left of image

                            {p00, p01, p02} <= {0,   in_RAM[(row_index-1)*COL + col_index],  in_RAM[(row_index-1)*COL + col_index +1]};
                            {p10, p11, p12} <= {0,   in_RAM[row_index*COL + col_index],      in_RAM[row_index*COL + col_index+1]};
                            {p20, p21, p22} <= {0,   0,                                      0};

                        end else begin                              // left column of image

                            {p00, p01, p02} <= {0,   in_RAM[(row_index-1)*COL + col_index],  in_RAM[(row_index-1)*COL + col_index + 1]};
                            {p10, p11, p12} <= {0,   in_RAM[row_index*COL + col_index],      in_RAM[row_index*COL + col_index +1]};
                            {p20, p21, p22} <= {0,   in_RAM[(row_index+1)*COL + col_index],  in_RAM[(row_index+1)*COL + col_index+1]};

                        end

                    end else if (col_index==COL-1) begin
                        
                        if(row_index==0) begin                      // top right of image

                            {p00, p01, p02} <= {0,                                         0,                                          0};
                            {p10, p11, p12} <= {in_RAM[row_index*COL + col_index-1],       in_RAM[row_index*COL + col_index],          0};
                            {p20, p21, p22} <= {in_RAM[(row_index+1)*COL + col_index-1],   in_RAM[(row_index+1)*COL + col_index],      0};

                        end else if(row_index>=ROW-1) begin         // bottom right of image
                            
                            {p00, p01, p02} <= {in_RAM[(row_index-1)*COL + col_index-1],   0,                                          0};
                            {p10, p11, p12} <= {in_RAM[row_index*COL + col_index-1],       in_RAM[row_index*COL + col_index],          0};
                            {p20, p21, p22} <= {0,                                         0,                                          0};

                        end else begin                              // right column of image
                            
                            {p00, p01, p02} <= {in_RAM[(row_index-1)*COL + col_index-1],   in_RAM[(row_index-1)*COL + col_index],      0};
                            {p10, p11, p12} <= {in_RAM[row_index*COL + col_index-1],       in_RAM[row_index*COL + col_index],          0};
                            {p20, p21, p22} <= {in_RAM[(row_index+1)*COL + col_index-1],   in_RAM[(row_index+1)*COL + col_index],      0};

                        end
                        
                    end else begin                                  // normal pixel

                            {p00, p01, p02} <= {in_RAM[(row_index-1)*COL + col_index-1],   in_RAM[(row_index-1)*COL + col_index],      in_RAM[(row_index-1)*COL + col_index+1]};
                            {p10, p11, p12} <= {in_RAM[row_index*COL + col_index-1],       in_RAM[row_index*COL + col_index],          in_RAM[row_index*COL + col_index+1]};
                            {p20, p21, p22} <= {in_RAM[(row_index+1)*COL + col_index-1],   in_RAM[(row_index+1)*COL + col_index],      in_RAM[(row_index+1)*COL + col_index+1]};
                        
                    end

                    out_RAM[row_index*COL + col_index] <= Gaussian_kernel(p00, p01, p02, p10, p11, p12, p20, p21, p22);
                    
                    if (col_index>=COL-1) begin
                        col_index <=0;
                        if (row_index>=ROW-1 && col_index>=COL-1)
                            GB_state <= GB_DONE;
                        else
                            row_index <= row_index + 1;
                    end else begin
                        col_index <= col_index + 1;
                    end

                end

                GB_DONE: begin
                    
                end

                default: begin
                    GB_state <= GB_IDLE;
                end

            endcase
            
        end else begin
            GB_state = GB_IDLE;
        end
    end



endmodule