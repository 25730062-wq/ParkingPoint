-- Parking Point | 주차면 식별 컬럼의 영구 삭제
-- 사전 조건: parking_slot 필드를 참조하지 않는 새 웹사이트가 이미 배포되고 예약 생성 테스트가 완료되어야 합니다.
-- 경고: 기존 주차면 식별 값은 복구되지 않습니다. 실행 전에 reservations 데이터를 백업하세요.
-- 예약 ID, 예약번호, 날짜/시간, 전화번호, 차량번호는 이 명령으로 삭제되지 않습니다.
-- 뷰/함수 등 외부 종속성이 존재하면 DROP COLUMN이 실패할 수 있습니다. CASCADE를 붙이지 마세요.
BEGIN;
ALTER TABLE public.reservations
  DROP COLUMN IF EXISTS parking_slot;
COMMIT;

-- 정상 삭제 확인: 결과가 0행이어야 합니다.
SELECT column_name
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'reservations'
  AND column_name = 'parking_slot';
