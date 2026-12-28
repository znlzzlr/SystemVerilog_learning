## 구현 과정

### Adder

| Version | 구현 내용                                            |
|---------|------------------------------------------------------|
| V1      | assign을 이용한 기본 8비트 가산기                    |
| V2      | always_comb과 조건문을 이용한 Carry 및 Overflow 구현 |
| V3      | Concatenation과 논리식을 활용한 회로 간소화          |

### Testbench

| Version | 구현 내용                                       |
|---------|-------------------------------------------------|
| V1      | 개별 출력값 검증                                |
| V2      | Concatenation을 활용한 출력값 동시 검증         |
| V3      | Task와 반복문을 활용한 전체 입력 조합 자동 검증 |

## 학습 기록

<details>
<summary>01. always_comb과 Latch</summary>

조합논리회로에서는 모든 입력 조건에 대해 출력값이 결정되어야 한다.

조건문에서 일부 출력값의 할당을 생략하면 이전 값을 유지하는
Latch가 추론될 수 있다.
해당 실습에서는 flag에서 실제로 발생하였음

해결 방법
- 모든 조건에 대해 출력값 할당
- 조건문 실행 전 기본값 할당

</details>

<details>
<summary>02. Concatenation과 비트 폭</summary>

연결 연산자 {}를 이용하면 여러 신호를 하나의 비트 벡터로 취급할 수 있다.

```systemverilog
assign {carry, y} = a + b;
```

9비트 덧셈 결과를 다음과 같이 분리한다.

- 최상위 1비트 → Carry
- 하위 8비트 → 덧셈 결과

별도의 조건문과 나머지 연산 없이 자리올림을 구현할 수 있다.

</details>

<details>
<summary>03. SystemVerilog의 숫자 표현</summary>

```text
8'd100
│ │ └── 실제 숫자
│ └──── 진법
└────── 비트 폭
```

| 표현        | 진법   |
|-------------|--------|
| 8'b00001010 | 2진수  |
| 8'o12       | 8진수  |
| 8'd10       | 10진수 |
| 8'h0A       | 16진수 |

위 표현은 모두 동일한 값을 나타낸다.

</details>

<details>
<summary>04. Logical Equality와 Case Equality</summary>

SystemVerilog의 4-state 자료형은 0, 1, X, Z를 표현한다.

| 연산자 | 의미                    |
|--------|-------------------------|
| ==     | 일반 동등 비교          |
| !=     | 일반 부등 비교          |
| ===    | X, Z를 포함한 동등 비교 |
| !==    | X, Z를 포함한 부등 비교 |

테스트벤치에서 예상하지 못한 X, Z를 검출하기 위해
Case Equality를 사용하였다.

```systemverilog
if ({c, o, y} === {expected_c, expected_o, expected_y})
```

</details>

<details>
<summary>05. Task를 활용한 테스트 자동화</summary>

반복되는 테스트 로직을 Task로 분리하여 코드의 중복을 줄였다.

- automatic을 사용하여 호출마다 독립적인 지역변수 공간 확보
- 입력값과 예상 출력값을 매개변수로 전달
- #1을 사용하여 조합논리 출력 갱신 대기
- 실제 출력값과 예상 출력값 비교
- 성공 및 실패 횟수 집계

```systemverilog
addercheck(10, 20, 30, 0, 0);
```

Task를 활용하여 검증 로직과 테스트 데이터를 분리할 수 있었다.

</details>

<details>
<summary>06. Reference Model 구현</summary>

설계한 회로와 독립적인 방식으로 예상 결과를 계산하였다.

| 검증 항목 | DUT                          | Reference Model                     |
|-----------|------------------------------|-------------------------------------|
| 덧셈 결과 | 8비트 출력                   | 32비트 정수 연산 후 하위 8비트 추출 |
| Carry     | 최상위 비트 분리             | 연산 결과가 255를 초과하는지 확인   |
| Overflow  | 입력과 출력의 부호 비트 비교 | Signed 변환 후 표현 범위 초과 확인  |

8비트 입력을 Signed 정수로 변환하는 방법

```systemverilog
signed_a = (input_a >= 128) ? input_a - 256 : input_a;
signed_b = (input_b >= 128) ? input_b - 256 : input_b;
```

동일한 구현 오류가 검증 코드에도 포함되는 것을 방지하기 위해
DUT와 다른 계산 방식을 사용하였다.

</details>

<details>
<summary>07. 시행착오 및 해결 과정</summary>

| 문제                    | 원인 및 해결                       |
|-------------------------|------------------------------------|
| 모듈 중복 선언          | 설계 코드와 테스트벤치 분리        |
| 연쇄 문법 오류          | 세미콜론 누락 확인                 |
| Carry 값 유지           | 모든 조건에서 플래그 할당          |
| Overflow 판정 오류      | Signed와 Unsigned 연산 구분        |
| 변수 참조 오류          | Task 매개변수의 Scope 확인         |
| 반복문 무한 반복 가능성 | 8비트 변수 대신 int 사용           |
| 과도한 콘솔 출력        | 실패한 테스트만 출력하고 결과 집계 |

</details>

## 검증 결과

8비트 입력 두 개에 대해 가능한 모든 이진 입력 조합을 검증하였다.

- 입력 A 범위: 0~255
- 입력 B 범위: 0~255
- 전체 테스트 수: 256 × 256 = 65,536
- 검증 대상: Y, Carry, Overflow
- Simulator: Icarus Verilog

```text
============================
TOTAL : 65536
PASS  : 65536
FAIL  :     0
============================
```

**전체 테스트 통과 (100%)**

## 실행 방법

```bash
iverilog -g2012 -o adder.vvp adder.sv tb_adder_v3.sv
vvp adder.vvp
```

## GTKWave 파형 분석

대표적인 입력 조합 5개를 선정하여 10ns 간격으로 입력하고,
GTKWave를 통해 Carry와 Overflow의 동작을 확인하였다.

### 1. Unsigned Decimal

![Unsigned Waveform](images/waveform_unsigned.png)

### 2. Signed Decimal

![Signed Waveform](images/waveform_signed.png)

### 3. 파형 비교 분석

| 시간(ns) | Unsigned 연산 | Signed 연산     | Carry | Overflow |
|---------:|---------------|-----------------|:-----:|:--------:|
|   0 ~ 10 | 10 + 20 = 30  | 10 + 20 = 30    |   0   |    0     |
|  10 ~ 20 | 127 + 1 = 128 | 127 + 1 → -128  |   0   |    1     |
|  20 ~ 30 | 255 + 1 → 0   | -1 + 1 = 0      |   1   |    0     |
|  30 ~ 40 | 128 + 128 → 0 | -128 + -128 → 0 |   1   |    1     |
|  40 ~ 50 | 255 + 255 → 254 | -1 + -1 = -2  |   1   |    0     |

### 4. 분석 결과

- Carry와 Overflow가 서로 독립적으로 발생함을 확인하였다.
- 동일한 비트 패턴도 Signed와 Unsigned에 따라 다르게 해석된다.
- GTKWave의 표시 형식을 변경해도 실제 신호 데이터는 변하지 않는다.
- 조합논리회로이므로 별도의 클럭 없이 입력 변화에 따라 출력이 갱신된다.
- 사용한 RTL 시뮬레이션에서는 실제 하드웨어의 전파 지연을 모델링하지 않았다.

## 학습 진행 상황

- [x] 기본 가산기 구현
- [x] Carry 및 Overflow 구현
- [x] Concatenation 활용
- [x] Task 기반 테스트벤치 구현
- [x] Reference Model 구현
- [x] 전체 입력 조합 전수 검증
- [x] GTKWave 파형 분석