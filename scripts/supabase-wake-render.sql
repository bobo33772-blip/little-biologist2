-- Render 무료 서버 깨우기 (Supabase pg_cron + pg_net)
--
-- 왜: Render 무료 서버는 15분 동안 요청이 없으면 잠들고, 다음 첫 요청(보통 로그인)이 1분 가까이 걸린다.
--     Supabase DB 안에서 5분마다 /api/health를 불러 서버가 잠들지 않게 한다.
--     /api/health는 서버가 DB에 SELECT 1을 한 번 보내므로, DB 쪽에도 주기적인 접속이 생긴다.
-- 어디서: Supabase 대시보드 > SQL Editor에 붙여 넣고 실행한다. 이미 운영 프로젝트(rzelqkcsfzotzuwjmnnz)에 적용돼 있다.
--         같은 이름의 작업은 cron.schedule이 덮어쓰므로 다시 실행해도 안전하다.
-- 무료 시간: Render 무료 시간은 작업 공간마다 한 달 750시간이다. 서버 하나를 24시간 켜 두면 최대 744시간(31일)이라
--            안에 들어온다. Render에 무료 웹 서비스를 하나 더 만들면 두 서비스가 시간을 나눠 쓰므로 이 작업을 다시 검토한다.
-- 끄기: select cron.unschedule('wake-render-api');

create extension if not exists pg_cron;
create extension if not exists pg_net with schema extensions;

-- 5분마다 서버 상태 확인 주소 호출. 잠든 서버가 깨는 데 1분 남짓 걸려서 제한 시간은 90초로 둔다.
-- 처음에는 10분이었는데, 잠든 서버를 깨우는 요청이 Render 앞단에서 429로 거절되는 일이 있어서 5분으로 줄였다
-- (거절돼도 잠드는 기준인 15분 안에 두 번 더 시도한다). 자세한 이유는 docs/devlog/008-wake-render-server.md.
select cron.schedule(
  'wake-render-api',
  '*/5 * * * *',
  $job$
    select net.http_get(
      url := 'https://little-biologist2.onrender.com/api/health',
      timeout_milliseconds := 90000
    );
  $job$
);

-- cron.job_run_details는 저절로 지워지지 않으므로 7일 넘은 실행 기록을 매일 지운다.
-- (pg_net 응답 기록 net._http_response는 기본 6시간 뒤 저절로 지워진다.)
select cron.schedule(
  'cleanup-cron-history',
  '17 3 * * *',
  $job$
    delete from cron.job_run_details where end_time < now() - interval '7 days';
  $job$
);

-- 잘 도는지 확인할 때
-- select status, start_time, return_message from cron.job_run_details
--   where jobid = (select jobid from cron.job where jobname = 'wake-render-api')
--   order by start_time desc limit 10;
-- select status_code, timed_out, error_msg, created from net._http_response order by created desc limit 10;
