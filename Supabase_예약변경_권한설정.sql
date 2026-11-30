-- Parking Point | 예약 변경/취소에 대한 본인 소유 레코드 업데이트 권한
-- Supabase Dashboard > SQL Editor에서 프로젝트 관리자가 한 번 실행합니다.
-- 기존 reservations 테이블·예약번호 트리거·저장된 예약정보는 변경하지 않습니다.
-- RLS는 그대로 켜 두고, 인증된 회원이 자신의 예약만 수정하도록 제한합니다.

BEGIN;
ALTER TABLE public.reservations ENABLE ROW LEVEL SECURITY;
GRANT USAGE ON SCHEMA public TO authenticated;
-- SELECT는 기존 RLS 정책을 통해 본인 데이터에만 접근할 수 있어야 합니다.
GRANT SELECT ON public.reservations TO authenticated;
GRANT UPDATE (start_at, end_at, phone_number, vehicle_number, price_krw, status)
  ON public.reservations TO authenticated;
DROP POLICY IF EXISTS parkingpoint_update_own_reservations ON public.reservations;
CREATE POLICY parkingpoint_update_own_reservations ON public.reservations
  FOR UPDATE TO authenticated
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));
COMMIT;

-- 정책 및 권한 확인(조회용)
SELECT policyname, cmd, permissive, roles, qual, with_check
FROM pg_policies WHERE schemaname = 'public' AND tablename = 'reservations';

-- 참고: 기존 RESTRICTIVE UPDATE 정책이 있는 경우 이 새 정책보다 우선해 제한될 수 있습니다.
-- 관리자가 기존 정책과 권한을 함께 점검해 주세요.
