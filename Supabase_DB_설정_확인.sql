-- 기존 테이블을 다시 만들지 않고 조회만 합니다. Supabase SQL Editor에서 실행하세요.
-- 결과: 두 테이블의 필수 컬럼, RLS 활성화, 회원별 정책, 트리거를 확인할 수 있습니다.
select table_name, column_name, data_type
from information_schema.columns
where table_schema='public'
  and table_name in ('profiles','reservations')
order by table_name, ordinal_position;

select c.relname as table_name, c.relrowsecurity as rls_enabled
from pg_catalog.pg_class c
join pg_catalog.pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relname in ('profiles','reservations');

select tablename, policyname, cmd, roles, qual, with_check
from pg_catalog.pg_policies
where schemaname='public' and tablename in ('profiles','reservations')
order by tablename, policyname;

select c.relname as table_name, t.tgname as trigger_name
from pg_catalog.pg_trigger t
join pg_catalog.pg_class c on c.oid=t.tgrelid
join pg_catalog.pg_namespace n on n.oid=c.relnamespace
where n.nspname='public'
  and c.relname in ('profiles','reservations')
  and not t.tgisinternal
order by c.relname, t.tgname;
