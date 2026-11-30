# Parking Point · Supabase 연동 및 이메일 확인 없는 테스트 안내

**기준:** `261128.zip` (2026-11-28) · 업데이트: 2026-11-30

이 프로젝트는 기존 디자인·애니메이션·주차장 데이터를 유지하고 회원가입/로그인 및 예약정보를 Supabase에 저장하는 GitHub Pages 시연용 버전입니다. **이메일은 계정 식별용으로만 사용하며, 소유 확인 메일이나 비밀번호 재설정 메일은 사용하지 않습니다.**

## 1. 반드시 먼저: Supabase 이메일 확인 끄기

1. Supabase Dashboard에서 `ParkingPoint` 프로젝트를 엽니다.
2. `Authentication` → `Sign In / Providers` → `Email`로 이동합니다.
3. 이메일/비밀번호 회원가입은 유지하고 **`Confirm email`을 `OFF`로 바꾼 다음 저장**합니다.
4. 기존에 이메일 확인 없이 가입했다가 **미인증 상태로 남은 계정**은 바로 로그인되지 않을 수 있습니다. 새로운 **가상 이메일**로 테스트 계정을 만들어 로그인해 보세요. 기존 계정을 삭제·수정하기 전에는 관련 예약 데이터가 있는지 확인하세요.

> **중요:** 클라이언트의 ZIP이나 JavaScript 코드로 Supabase 서버의 `Confirm email` 정책을 끌 수 없습니다. 이 설정이 ON이면 본 파일로도 가입 후 세션이 생성되지 않으며 `Email not confirmed` 오류가 발생할 수 있습니다. 로그인 화면에는 문제를 구분하기 위한 안내만 표시됩니다.

`Authentication → URL Configuration`의 이메일 인증·비밀번호 재설정용 리디렉션 URL은 **이 발표용 흐름에서 필요하지 않습니다.**

## 2. 저장 위치와 기능

| 데이터 | 저장 위치 | 설명 |
|---|---|---|
| 이메일·비밀번호 | Supabase Auth | 이메일은 로그인 ID 용도. 비밀번호는 Supabase Auth가 처리(평문 저장 금지) |
| 회원 ID·닉네임 | `public.profiles` | Auth ID와 연결 |
| 예약번호, 주차장, 예약자, 전화번호, 차량번호, 날짜, 시간, 상태 | `public.reservations` | 예약번호는 기존 DB 트리거에서 생성 |
| 이전 예약 전화번호·차량번호 | `public.reservations` 조회 | 다음 예약에서 자동 채우며 수정 가능 (B 방식) |
| 즐겨찾기 | LocalStorage | 회원 ID별 저장 |
| 예약 중 입력 초안 | SessionStorage | 예약 확정 시 제거 |

**이메일 인증 메일 발송, 인증 링크, 이메일을 통한 비밀번호 재설정 버튼과 페이지는 제거했습니다.** 기존 `profiles`, `reservations` 테이블과 예약번호 트리거는 다시 만들지 마세요. RLS 정책은 유지하고 테스트 계정 A/B 간 서로의 예약정보를 읽지 못하는지 확인해야 합니다.

## 3. 기존 GitHub Pages에 적용

1. 기존 저장소 백업(예: `Code → Download ZIP`), 팀원과 변경점 검토.
2. 본 ZIP을 해제하고 `ParkingPoint-main` **내부 파일과 폴더**를 저장소 최상위에 반영합니다. ZIP 자체만 올리지 마세요.
3. 기존 저장소에 `pages/reset-password.html`이 있다면 **그 파일을 삭제**합니다(옛 메일 재설정 페이지). 변경 파일만 올리는 경우 삭제를 놓치기 쉬우니 주의하세요.
4. GitHub Pages가 배포된 뒤 최신 버전을 열어 테스트합니다. 브라우저 캐시 때문에 구버전이 보이면 강력 새로고침하거나 시크릿 창으로 확인하세요.
5. 현재 GitHub Pages 주소: `https://25730062-wq.github.io/ParkingPoint/`

## 4. 테스트 순서

1. **Confirm email OFF 저장 확인** → 새 가상 이메일과 비밀번호/닉네임으로 회원가입 → 로그인.
2. Supabase `Authentication → Users`에서 계정이 생성되었는지 확인. `profiles`의 닉네임 연동 확인.
3. 예약 생성 → DB에서 `reservation_number`, `phone_number`, `vehicle_number` 확인.
4. 다음 예약에서 이전 전화번호·차량번호 자동 입력 및 수정 가능 여부 확인.
5. 마이페이지 내역 조회·예약 취소 → `reservations`의 상태 확인.
6. 다른 계정으로 로그인해 회원별 분리 테스트. 즐겨찾기 등록 후 새로고침하여 LocalStorage 유지 확인.

문제가 발생하면 웹사이트의 에러 문구와 Supabase `Authentication → Users`의 사용자 상태를 확인하세요. 실제 Supabase 서버에서는 아직 이 ZIP의 가입/로그인/예약 성공을 검증하지 않았습니다.

## 5. 보안과 범위

- `js/supabase-config.js`에는 **공개용 URL/Publishable Key만** 넣습니다. Secret Key, service_role 키, DB 비밀번호를 GitHub에 올리면 안 됩니다.
- `Confirm email OFF`는 실제 이메일 소유 여부를 검증하지 않으므로 **학습·발표용 테스트 계정으로만 사용**하세요. 실제 개인정보를 수집하거나 실서비스를 운영할 때는 인증·계정 복구 및 보안 정책을 다시 설계해야 합니다.
- 이전 버전의 LocalStorage 계정/예약은 Supabase로 자동 이전되지 않습니다.
- DB 설정 점검에는 포함된 `Supabase_DB_설정_확인.sql`을 사용할 수 있습니다. 이 파일은 조회용입니다.

## 6. 이번 수정 범위

- `js/app.js`: 회원가입에서 `emailRedirectTo` 제거, 이메일 확인 문제 시 설정 안내, 이메일 재설정 로직 제거.
- `pages/login.html`: 비밀번호 재설정 버튼·메일 발송 폼 제거.
- `pages/reset-password.html`: 파일 제거.
- `README.md`와 이 안내서: 설정 방법 정정.
- 그 외 HTML/CSS/이미지/애니메이션/주차장 데이터는 변경하지 않았습니다.
