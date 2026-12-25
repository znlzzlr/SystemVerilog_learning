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
        // 10, 20을 10진수 8비트로 넣음
        /*
        8'd100
        │ │ └── 실제 숫자
        │ └──── 진법
        └────── 비트 폭
        */
        a = 8'd10;
        b = 8'd20;
        // 조합논리 출력 갱신 대기
        #1;
        // 정상적으로 30이 출력되는지 확인
        if (y == 8'd30)
            $display("TEST 1 PASS");
        else
            $display("TEST 1 FAIL");

        // 10진수 100, 55
        a = 8'd100;
        b = 8'd55;
        #1;

        if (y == 8'd155)
            $display("TEST 2 PASS");
        else
            $display("TEST 2 FAIL");

        a = 8'd255;
        b = 8'd1;
        #1;

        if (c == 1'b1)
            $display("TEST 3 PASS (carry)");
        else
            $display("TEST 3 FAIL (carry)");
        
        a = 8'd128;
        b = 8'd128;
        #1;

        if (o == 1'b1)
            $display("TEST 4 PASS (over)");
        else
            $display("TEST 4 FAIL (over)");


        $finish;
    end

endmodule