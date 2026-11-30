# Parking Point — Supabase 연동 적용 안내

**기준 원본:** `261128.zip` (2026-11-28 업로드)

이 ZIP에는 최신 원본 화면·이미지·스타일을 유지하면서 `js/app.js`의 계정 및 예약 데이터 처리 부분을 Supabase Auth/Database로 연동한 코드가 들어 있습니다. `js/supabase-config.js`에는 사용자가 제공한 **공개용 Project URL 및 Publishable Key**가 설정되어 있습니다.

> 중요: 앱에서 Supabase로의 실시간 접속은 이 제작 환경에서 검증할 수 없었습니다. 코드 문법/HTML 구조를 확인하고 브라우저 내 **모의 Supabase 응답**으로 예약 자동 입력, 수정값 유지, 예약 등록, 회원별 구분, 취소 요청을 테스트했습니다. 아래 절차로 실제 테스트 계정을 만들어 최종 확인해야 합니다.

## 1. 기존 Supabase DB는 다시 생성하지 마세요

이전 SQL을 이미 실행했고 `profiles`, `reservations`가 만들어졌다면 **초기 테이블 생성 SQL을 다시 실행할 필요가 없습니다.** 이 버전의 코드는 이전에 제공한 `ParkingPoint_Supabase_01_schema.sql`의 컬럼명에 맞춰 작성했습니다.

- Authentication: 이메일/비밀번호, 회원 UUID
- `public.profiles`: `id`, `nickname`, `created_at`
- `public.reservations`: `id`, `reservation_number`, `user_id`, `parking_id`, `parking_name`, `parking_address`, `parking_slot`, `reservation_name`, `phone_number`, `vehicle_number`, `start_at`, `end_at`, `price_krw`, `status`, `checked_in_at`, `created_at`, `updated_at`
- 기존 SQL의 `PK-YYMMDD-0000001` 형식 예약번호 생성 트리거와 중복 예약 차단 제약 활용
- `profiles` 및 `reservations`의 RLS 정책을 활성화해야 합니다. 함께 제공한 `Supabase_DB_설정_확인.sql`은 **조회 전용** 확인 쿼리입니다.

## 2. GitHub에 업로드

`ParkingPoint-main` 폴더 **내부의 모든 파일과 폴더**(`index.html`, `js`, `pages`, `css`, `data`, `assets` 등)를 저장소 최상위에 올립니다. ZIP만 올리면 GitHub Pages에서 사이트가 실행되지 않습니다. 기존 `main` 브랜치의 파일을 업데이트한 후 GitHub 저장소의 `Settings → Pages`에서 `Deploy from a branch → main / (root)`를 선택합니다(이미 배포 중이면 기존 설정 유지).

**유의:** `pages/wireframe_version_*.html`은 기존 시연 기록으로, 이번 Supabase 연동 대상 화면이 아닙니다.

## 3. Supabase의 이메일 인증 및 리디렉션 URL 설정

Supabase Dashboard에서 `Authentication → Providers → Email`의 이메일 사용 및 확인 메일 설정을 확인합니다.

`Authentication → URL Configuration`에서 다음을 프로젝트의 **실제 GitHub Pages 주소**로 설정합니다.

- **Site URL:** `https://<GitHub아이디>.github.io/<저장소명>/`
- **Redirect URLs** 허용 목록:
  - `https://<GitHub아이디>.github.io/<저장소명>/pages/login.html`
  - `https://<GitHub아이디>.github.io/<저장소명>/pages/reset-password.html`

사용자가 제공한 주소는 Supabase REST API `/rest/v1/`까지 포함되어 있었지만, 앱 연결에는 `/rest/v1/` 없이 프로젝트의 기본 URL을 사용합니다(설정 완료됨).

가입 메일 확인이 켜져 있으면 사용자에게 인증 메일을 확인하라는 안내가 표시됩니다. 메일 인증을 완료한 뒤 로그인해야 합니다. 발표 편의를 이유로 확인 메일 기능을 끄려면 교수님 요구사항과 개인정보 취급 방침을 먼저 검토하세요.

## 4. 각 기능의 저장 위치

| 기능 | 저장 위치 | 동작 |
|---|---|---|
| 회원가입 | Supabase Auth / `profiles` | 이메일/비밀번호 인증, 닉네임 프로필 생성 |
| 로그인 | Supabase Auth | 인증 토큰을 SDK가 관리. 기존 로컬 비밀번호 인증 제거 |
| 예약 생성 | `reservations` | 예약번호는 DB 트리거가 생성. DB INSERT 성공 시 완료 화면 이동 |
| 마이페이지 / 예약 상세 | `reservations` | 로그인 회원 자신의 예약만 조회 |
| 예약 취소 / 입차 / 종료 / 30분 연장 | `reservations` | 변경사항을 DB UPDATE; 실패 시 오류 표시 |
| 최근 예약 전화번호/차량번호(B 방식) | `reservations` 조회 | 최신 예약값을 다음 예약 폼에 자동 입력, 수정 가능 |
| 즐겨찾기 | **LocalStorage** | 회원 UUID별 별도 키. 로그인 전 게스트 목록도 별도 보관 |
| 예약 작성 중 입력값 | **SessionStorage** | 현재 탭의 임시 초안. 예약 확정/로그아웃 시 삭제 |
| 서울시 주차장 데이터 | `data/parking-data.js` | 기존 목록 유지 |

**B 방식 우선순위**: 사용자가 지금 예약에서 입력·수정한 값 > 해당 회원의 가장 최근 예약의 전화번호·차량번호 > 빈칸. 첫 예약에는 빈칸으로 시작합니다. 예약이 취소되더라도 '가장 최근에 생성한 예약'은 자동 입력에 사용할 수 있습니다.

**기존 LocalStorage 데이터 주의**: 이전 시연용 회원 계정 및 예약 기록은 Supabase 계정/예약으로 **자동 이전되지 않으며**, 구버전의 계정/예약 캐시는 브라우저에서 정리합니다. 안전을 위해 기존 비밀번호 해시를 로그인에 사용하지 않습니다. 즐겨찾기만 LocalStorage에 계속 유지하며 기존의 공용 즐겨찾기 목록은 게스트 목록으로 자동 복사해 보존합니다.

## 5. 실제 발표 전 테스트

1. GitHub Pages 사이트를 열어 회원가입 A → 이메일 인증(필요 시) → 로그인
2. 주차장 예약 → **전화번호·차량번호 입력** → 예약 완료 화면에서 `PK-...` 예약번호 확인
3. Supabase Table Editor → `reservations`에서 예약 기록 생성 확인 (예: `phone_number`, `vehicle_number`, `reservation_number`)
4. 두 번째 예약 → **이전 번호 자동 입력** 확인, 전화번호와 차량번호를 바꿔서 예약
5. 세 번째 예약 → **변경한 번호**가 자동 입력되는지 확인
6. 마이페이지 예약 조회/취소 → Supabase의 `status` 변경 확인
7. 로그아웃 → 다른 회원 B로 로그인 → 회원 A의 예약/연락처가 표시되지 않는지 확인
8. 즐겨찾기 등록 → 새로고침 → 유지되는지 확인 (브라우저 LocalStorage)
9. DB 예약번호 중복이 발생하지 않는지, 같은 주차장·주차면·시간대 중복 예약이 차단되는지 테스트
10. 휴대전화에서 GitHub Pages 주소를 접속해 재확인

실제 개인정보 대신 **가상의 테스트 전화번호·차량번호**를 사용해 주세요.

## 6. 보안 및 프로토타입 제한

- `js/supabase-config.js`의 **Publishable Key**는 브라우저 코드에 공개되는 키입니다. **Secret Key, `service_role`, DB 비밀번호**는 절대 넣지 마세요.
- 이전 SQL의 RLS/권한이 회원별 데이터 접근을 제한하지만, 다른 계정으로 로그인해 실제 RLS 동작을 검증해야 합니다.
- 현재 예약 가능 여부 UI에는 기존 주차장 데이터와 **자기 계정 예약**이 반영됩니다. 다른 회원의 예약 내역은 RLS 때문에 읽지 않으며, **DB의 중복 예약 제약**이 최종적으로 겹치는 예약 저장을 막습니다. 따라서 지도/화면의 잔여 주차면은 실제 현장 실시간 정보가 아닙니다.
- 예약 취소·입차·종료·연장과 금액은 **프로토타입 시연용**입니다. 이전 설계 SQL은 클라이언트가 본인 예약의 `status`, `end_at`, `price_krw`를 직접 바꾸도록 허용합니다. 실제 운영하려면 서버 측 RPC로 상태 전이, 가격, 시간, 현장 예약 가능 여부를 검증해야 합니다.
- 여러 브라우저/기기에서 **즐겨찾기 동기화는 되지 않습니다**. LocalStorage 필수 조건을 유지한 결과입니다.
- CDN에서 Supabase SDK를 로드하므로 **인터넷 연결이 필요**합니다.

## 7. 수정 범위

- 변경: `js/app.js`, `pages/login.html`, `README.md` 상단의 안내
- 추가: `js/supabase-config.js`, `pages/reset-password.html`, `SUPABASE_적용_안내.md`, `Supabase_DB_설정_확인.sql`
- 기존 페이지들의 HTML `head`에 Supabase SDK와 설정 파일 로드 스크립트만 추가했습니다.
- 유지: `css/style.css`, 이미지 파일 전체, 애니메이션, `data`의 주차장 정보 등

외부 데이터 / 지도 자료는 기존 파일 그대로 두었습니다.
