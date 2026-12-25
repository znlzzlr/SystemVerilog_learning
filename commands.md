컴파일
iverilog -g2012 -o [실행파일이름] [모듈파일명.sv] [테스트벤치파일명.sv]
iverilog -g2012 -o adder.vvp adder.sv tb_adder.sv

실행파일 실행
vvp [실행파일이름]
vvp adder.vvp

파형뷰어
gtkwave [파형파일이름.vcd]