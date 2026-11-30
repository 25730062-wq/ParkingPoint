-- Parking Point | 배포 전에 실행하는 선택적 호환성 조정 (기존 DB는 그대로 유지)
-- 이 쿼리는 컬럼을 지우지 않고 NOT NULL 의무만 해제합니다.
-- 새 웹사이트가 parking_slot 없이 INSERT해도 오류가 나지 않도록 하는 전환 단계입니다.
-- 기존 코드가 임시 주차면 문자열을 보내더라도 해당 입력은 계속 허용됩니다.
-- 실행 전 팀원과 배포 순서를 합의하고 DB 데이터를 백업하세요.
ALTER TABLE public.reservations
  ALTER COLUMN parking_slot DROP NOT NULL;
