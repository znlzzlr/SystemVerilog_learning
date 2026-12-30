module tb_seg_v1;
    logic [3:0] test_number;
    logic test_active_low;
    
    logic [6:0] for_test; // 검증 및 대조용 변수
    logic [6:0] test_seg;

    logic [0:15] pattern [6:0]; 
    // 어떤 숫자에서 해당하는 위치의 LED가 켜지는지 기록
    // 테이블에서 비트 순서 거꾸로 써서 비트 배열을 15:0 -> 0:15 로 수정

/*
logic [6:0] arr [0:9];
      └─┬─┘     └─┬─┘
        │         └── 원소의 인덱스 (10개)
        └──────────── 각 원소의 크기 (7비트)

        // 변수에서도 해당: 
        // 선언명 앞의 크기는 해당 선언명 하나의 크기를 의미
        // 선언명 뒤의 크기는 독립적인 개수를 의미
*/

    initial begin
        pattern[0] = 16'b1011_0111_11_000000; // a
        pattern[1] = 16'b1111_1001_11_000000; // b
        pattern[2] = 16'b1101_1111_11_000000; // c
        pattern[3] = 16'b1011_0110_11_000000; // d
        pattern[4] = 16'b1010_0010_10_000000; // e
        pattern[5] = 16'b1000_1111_11_000000; // f
        pattern[6] = 16'b0011_1110_11_000000; // g
    end


    seg_v1 dut(
        .number    (test_number),
        .seg       (test_seg),
        .active_low(test_active_low)
    );

    integer pass_count = 0;
    integer fail_count = 0;


    task automatic segment_checker (input logic active_in, input logic [3:0] num_in);

        // 테스트 수행
        test_active_low = active_in;
        test_number = num_in;

        #10;

        // test변수들에 할당을 완료하면 test_seg의 값이 확정됨 (7비트)
        // 그러면 이걸 저 패턴 테이블이랑 어떻게 대조하지
        // 각 패턴의 요소들을 돌면서 각 요소의 num_in번째 인덱스를 확인해야할 듯 
        // >> 걔네들을 하나로 합쳐서 test_seg랑 같으면 맞는거지
        
        for (integer i = 0; i < 7; i++) begin
            for_test[i] = pattern[i][num_in];
        end

        // 액티브로우 반영
        if (active_in === 1'b1)
                for_test = ~for_test;
        
        // 검증 테이블 기준 비트와 실제 회로 내부 비트의 일치여부
        if (for_test === test_seg)begin
            $display("[PASS] / 입력값: %d / 실제출력: %b / 패턴비트: %b", num_in, test_seg, for_test);
            pass_count++;
        end
        else begin
            $display("[FAIL] / 입력값: %d / 실제출력: %b / 패턴비트: %b", num_in, test_seg, for_test);
            fail_count++;
        end
    endtask



    initial begin

        $dumpfile("seg_v1.vcd");
        $dumpvars(0, tb_seg_v1);
        
        for (integer i = 0; i < 16; i = i + 1) begin
            segment_checker(0, i);
            #10;
            segment_checker(1, i);
            #10;
            $display("-------------");
        end   

        $display("PASS: %d / FAIL: %d", pass_count, fail_count);

        $finish;
    end

endmodule
