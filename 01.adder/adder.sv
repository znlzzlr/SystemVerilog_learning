module adder (
    input  logic [7:0] a,
    input  logic [7:0] b,
    output logic [7:0] y,
    output logic carry,
    output logic overflowflag
);

//  first code
//  assign y = a + b;

/*  second code
    always_comb begin : adder
    y = (a + b);
    overflowflag = 0;
        if (255 < a + b) begin
            carry = 1;
        end
        else
            carry = 0;
        if (a[7] == b[7] && y[7] != a[7])
            overflowflag = 1;
    end
*/

    
    assign {carry, y} = (a + b);
    assign overflowflag = (a[7] == b[7] && y[7] != a[7]);
    // if문을 사용하지 않기 때문에 assign으로 충분

endmodule