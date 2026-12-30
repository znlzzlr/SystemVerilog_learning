module seg_v1(
    input  logic [3:0] number,
    input  logic       active_low,
    output logic [6:0] seg
);

    logic [6:0]  pattern;

// 이렇게 작성하면 seg 할당문이 더 위에 있더라도 pattern이 변화하면 assign이 작동하여 seg에 바로 반영됨
// assign seg = pattern ^ {7{active_low}}; 

    always_comb begin // 블록 내부에서 직접 값을 할당하는 변수 (seg, pattern)은 암시적 감지 목록에서 제외됨
        
        case (number)
            0: pattern = 7'b0111111;
            2: pattern = 7'b1011011;
            1: pattern = 7'b0000110;
            3: pattern = 7'b1001111;
            4: pattern = 7'b1100110;
            5: pattern = 7'b1101101;
            6: pattern = 7'b1111101;
            7: pattern = 7'b0100111;
            8: pattern = 7'b1111111;
            9: pattern = 7'b1101111;
            default: pattern = 7'b0000000; // 입력(number): 10 ~ 15
        endcase

        seg = pattern ^ {7{active_low}}; // 
    end
endmodule
