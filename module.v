module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);
    wire [63:0] z;
    AddRoundKey AddRoundKey_dut (plaintext, secretKey, z);
    wire [63:0] keys [10:0];
    assign keys[0] = secretKey;
    wire [63:0] text [10:0];
    assign text[0] = z;
    genvar i;
    generate
        for (i=0; i<10; i=i+1) begin
            NextKey NextKeyi (keys[i], keys[i+1]);
            Round Roundi (text[i],keys[i+1],text[i+1]);
        end
    endgenerate
    assign ciphertext = text[10];
endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    wire [63:0] x;
    wire [63:0] y;
        
    genvar j;
    generate
        for (j=1; j<=16; j=j+1) begin
            SBox SBoxj (currentState[4*j-1 : 4*j-4], x[4*j-1 : 4*j-4]);
        end
    endgenerate
    ShiftRows ShiftRows_uut (x, y);
    AddRoundKey AddRoundKey_uut (y, roundKey, nextState);
 
endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);
    wire x1, x2, x3, x4;
    assign x1 = in[3];
    assign x2 = in[2];
    assign x3 = in[1];
    assign x4 = in[0];

    assign out[3] = (~x1 & ~x2 & ~x3 & x4) | (x1 & ~x2 & ~x3 & ~x4) | (~x1 & x2 & ~x4) | (x2 & x3 & x4) | (x1 & x3 & x4) | (x1 & x2 & x4);
    assign out[2] = (~x1 & x2 & x3 & ~x4) | (~x1 & ~x3 & ~x4) | (x1 & x2 & ~x3) | (x1 & ~x2 & x3) | (~x2 & x3 & x4);
    assign out[1] = (~x3 & x4) | (~x2 & ~x3 & ~x4) | (x1 & ~x2 & ~x4) | (~x1 & x2 & x3 & ~x4);
    assign out[0] = (x2 & ~x3 & ~x4) | (~x1 & ~x3 & x4) | (x2 & x3 & ~x4) | (x1 & x3 & ~x4) | (x1 & x2 & x3);
endmodule

module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);
    assign nextKey[63:4] = currentKey[59:0];
    assign nextKey[3:0] = currentKey[63:60];
endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);
    assign nextState[15:0] = currentState[15:0];
    assign nextState[31:20] = currentState[27:16];
    assign nextState[19:16] = currentState[31:28];
    assign nextState[47:40] = currentState[39:32];
    assign nextState[39:32] = currentState[47:40];
    assign nextState[63:60] = currentState[51:48];
    assign nextState[59:48] = currentState[63:52];

endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    assign nextState[63:0] = roundKey[63:0] ^ currentState[63:0];

endmodule
