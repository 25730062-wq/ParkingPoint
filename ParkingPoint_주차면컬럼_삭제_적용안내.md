# Parking Point · `parking_slot` 완전 삭제 안내 (2026-11-30)

기준 원본: 사용자 제공 `ParkingPoint_1130_13.zip`. **기존 화면, CSS 애니메이션, 예약 변경·취소, Supabase Auth, 회원별 예약정보, LocalStorage 즐겨찾기는 유지**합니다.

## 변경된 파일
- `js/app.js`: DB 조회 매핑에서 `row.parking_slot` 제거; 예약 `insert` 요청에서 `parking_slot` 제거; 구버전의 임시 주차면 생성 함수 제거; 시연용 예약 가능 면수와 예약 변경·연장 중복검사에서 주차면 인자 제거.
- `README.md`: 이전의 DB 호환용 주차면 문자열 기록 설명을 최신 구조에 맞게 수정.
- `ParkingPoint_1단계_배포준비.sql`: 새/구버전 간 전환을 위한 `parking_slot NOT NULL` 제약 해제(컬럼은 유지). 기존 앱을 유지하면서 새 앱을 올릴 때 필요.
- `ParkingPoint_2단계_parking_slot_완전삭제.sql`: `parking_slot` 컬럼과 기존 값을 최종 삭제.

`pages/reserve.html`, `css/style.css`, `assets/`와 기타 페이지는 원본 그대로 유지했습니다. 화면의 '전체 주차면'이나 '예약 가능 면수'는 공공데이터의 용량/시연용 수치이며 개별 예약 `parking_slot` DB 컬럼과 다릅니다. 구형 `pages/completed.html`의 '이용 방식: 주차면 지정 없음'은 DB 컬럼을 참조하지 않는 고정 문구입니다.

## 적용 권장 순서 (기존 사이트를 최대한 유지하면서 전환)
1. Supabase `reservations` 테이블 데이터를 CSV 등으로 백업하고, GitHub 현재 브랜치도 백업합니다.
2. Supabase SQL Editor에서 **`ParkingPoint_1단계_배포준비.sql`** 실행. 기존 컬럼은 남겨 둡니다.
3. 제공된 수정 ZIP의 `ParkingPoint-main/` 내부 파일들을 GitHub에 반영해 GitHub Pages를 새 버전으로 배포합니다. HTML이나 CSS는 기존 원본과 동일합니다.
4. GitHub Pages에서 테스트 계정으로 신규 예약을 확정해 `reservations`에 행이 저장되는지 확인합니다. 자동 입력/예약 변경/취소도 점검합니다.
5. **`ParkingPoint_2단계_parking_slot_완전삭제.sql`** 실행. SQL Editor의 검증 SELECT에서 결과가 0행인지 확인합니다.
6. 새 예약 생성, 기존 예약 조회, 변경, 취소, 예약번호 발급, 즐겨찾기 확인을 다시 테스트합니다.

주의: SQL 실행과 GitHub 배포의 간격 동안 다른 사용자가 접근하면 예전/새 코드가 혼재할 수 있습니다. 최종 삭제는 모든 배포된 클라이언트가 새 코드를 사용한 뒤 실시하세요. 캐시된 오래된 페이지는 새로고침해 주세요. 학교 발표용 프로토타입으로서 '예약 가능 면수'는 다른 회원의 예약을 모두 집계하는 실시간 재고가 아닙니다.

Supabase 쿼리 편집기의 이름은 각각 `ParkingPoint_Drop_Parking_Slot_NotNull` 및 `ParkingPoint_Remove_Parking_Slot`으로 해도 됩니다.
