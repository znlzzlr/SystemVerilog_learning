module tb;

    logic [7:0] a;
    logic [7:0] b;
    logic [7:0] y;
    logic c;
    logic o;

    adder dut (
        .a (a),
        .b (b),
        .y (y),
        .carry (c),
        .overflowflag (o)
    );

    initial begin
        a = 8'd10;
        b = 8'd20;
        #1; // 이 타이밍에 adder.sv를 통해 c, o, y가 만들어지는 듯
        if ({c, o, y} === {1'b0, 1'b0, 8'd30})
            $display ("TEST PASS | a=%d b=%d y=%d carry=%b overflow=%b",
         a, b, y, c, o);
        else
            $display ("TEST FAIL | a=%d b=%d y=%d carry=%b overflow=%b",
         a, b, y, c, o);
        // === 는 x(알 수 없는 값), z(하이 임피던스) 까지 비교를 진행, 결과는 항상 0 or 1

        a = 8'd128;
        b = 8'd128;
        #1;
        if ({c, o, y} === {1'b1, 1'b1, 8'd0})
            $display ("TEST PASS | a=%d b=%d y=%d carry=%b overflow=%b",
         a, b, y, c, o);
        else
            $display ("TEST FAIL | a=%d b=%d y=%d carry=%b overflow=%b",
         a, b, y, c, o);
         
        $finish;
    end

endmodule