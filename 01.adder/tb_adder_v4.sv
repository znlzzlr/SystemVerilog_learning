// 시간 단위를 명시 (#1 당 10ns)
`timescale 1ns/1ps

module tb;

    logic [7:0] a;
    logic [7:0] b;
    logic [7:0] y;
    logic c;
    logic o;

    int pass_count = 0;
    int fail_count = 0;

    adder dut (
        .a (a),
        .b (b),
        .y (y),
        .carry (c),
        .overflowflag (o)
    );

    task automatic addercheck (
    // 사용할 매개변수들 선언 (어째서 C와 달리 블록으로 작성하는가 > 단순 가독성 때문으로 예상))
    // 기존 구조에서 변화하는 값은 input 2개, output, carry, overflowflag로 총 5개
    input logic [7:0] in_a,
    input logic [7:0] in_b,
    input logic [7:0] expected_y,
    input logic expected_c,
    input logic expected_o
    );

    // 테스트 수행

    a = in_a;
    b = in_b;
    #10; // 이 타이밍에 adder.sv를 통해 c, o, y가 만들어지는 최소한의 여유를 주는 듯

    if ({c, o, y} === {expected_c, expected_o, expected_y}) begin
        pass_count++;
        $display ("TEST PASS | a=%d b=%d y=%d carry=%b overflow=%b",
         in_a, in_b, y, c, o);         
        $display("-----------------------------------------------");
    end
    else begin
        fail_count++;
        $display("TEST FAIL | a=%d b=%d", a, b);
        $display("Expected  | y=%d carry=%b overflow=%b",
         expected_y, expected_c, expected_o);
        $display("Actual    | y=%d carry=%b overflow=%b",
         y, c, o);
        $display("-------------------------------------");     
    end
    endtask

    initial begin

        $dumpfile("adder.vcd"); // 파형 데이터를 저장할 파일 지정
        $dumpvars(0, tb); // 기록할 신호의 범위를 지정 
        // 0: 지정한 모듈과 모든 하위계측을 기록
        // tb: 기록을 시작할 최상위 모듈 이름 (현재 선택된 모듈: tb)

        //          a    b    y   c  o
        addercheck(10,  20,  30,  0, 0);
        addercheck(127,  1, 128,  0, 1);
        addercheck(255,  1,   0,  1, 0);
        addercheck(128,128,   0,  1, 1);
        addercheck(255,255, 254,  1, 0);
        





//        int input_a;
//        int input_b;
//        int output_y;
//        logic para_carry;
//        logic para_over;
//
//        int signed_a, signed_b, signed_out;
//
//        for (int j = 0; j < 256; j++)begin
//            for (int i = 0; i < 256; i++)begin
//                // flag초기화
//                para_carry = 0;
//                para_over = 0; 
//
//                // 각 반복문 루프마다 값을 할당하고 output_y 계산
//                input_a = i;
//                input_b = j;
//                output_y = input_a + input_b;
//
//                // 캐리 조건
//                if (output_y > 255)begin
//                    para_carry = 1;                    
//                end
//                // 오버플로우 조건 (인풋들이랑 아웃풋의 부호를 비교)
//                
//            //  if (input_a < 128 && input_b < 128 && output_y > 127 || input_a > 127 && input_b > 127 && output_y > 256)
//            //  para_over = 1;                             
//                
//
//                signed_a = (input_a >= 128) ? input_a - 256 : input_a;
//                signed_b = (input_b >= 128) ? input_b - 256 : input_b;
//                signed_out = signed_a + signed_b;
//                if (!(-128 <= signed_out) || !(signed_out <= 127))
//                    para_over = 1;
//                
//
//                // Task에 준비된 값들을 제공하여 검사 실행 (이때 int정수는 8비트로 잘려서 들어간다)
//                addercheck(input_a, input_b, output_y, para_carry, para_over);
//            //  addercheck(input_a[7:0], input_b[7:0], output_y[7:0], para_carry, para_over); (잘려서 들어감을 명시한 모습)
//            end // ifor
//        end // jfor

        $display("============================");
        $display("TOTAL : %0d", pass_count + fail_count);
        $display("PASS  : %0d", pass_count);
        $display("FAIL  : %0d", fail_count);
        $display("============================");

        $finish;    
    end 
endmodule