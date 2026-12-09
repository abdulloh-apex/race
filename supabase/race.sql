-- Crown Racers (first called Hex Racers): race times and wins for the online leaderboard
-- Run this once in Supabase: SQL Editor -> New query -> paste everything -> Run.
-- It uses the same players as Powder Rush (public.pr_players), so run Powder Rush's
-- leaderboard.sql first. Players never sign in: each browser has a secret token.
-- Everything goes through the functions below, so the table itself is locked.

create table if not exists public.hr_stats (
  player_id  bigint primary key references public.pr_players (id) on delete cascade,
  t0 integer, t1 integer, t2 integer, t3 integer, t4 integer, t5 integer,  -- best 3-lap time per track, in milliseconds
  wins       integer     not null default 0,
  races      integer     not null default 0,
  last_at    timestamptz,
  updated_at timestamptz not null default now()
);
create index if not exists hr_stats_t0 on public.hr_stats (t0);
create index if not exists hr_stats_t1 on public.hr_stats (t1);
create index if not exists hr_stats_t2 on public.hr_stats (t2);
create index if not exists hr_stats_t3 on public.hr_stats (t3);
create index if not exists hr_stats_t4 on public.hr_stats (t4);
create index if not exists hr_stats_t5 on public.hr_stats (t5);
create index if not exists hr_stats_wins on public.hr_stats (wins desc);

alter table public.hr_stats enable row level security;
revoke all on public.hr_stats from anon, authenticated;

-- save a finished race. Times faster than a track allows are refused,
-- and a player can only save one race every 25 seconds.
create or replace function public.hr_submit(p_id bigint, p_token uuid, p_track integer, p_ms integer, p_place integer)
returns json
language plpgsql security definer set search_path = public as $$
declare
  fastest integer[] := array[35000, 37000, 42000, 40000, 43000, 48000];  -- Splash Bay, Candy Canyon, Frosty Peaks, Lava Loop, Slime Twist, Neon Night
  r public.hr_stats;
begin
  perform 1 from public.pr_players where id = p_id and token = p_token;
  if not found then return json_build_object('ok', false, 'error', 'auth'); end if;
  if p_track is null or p_track < 0 or p_track > 5 then return json_build_object('ok', false, 'error', 'bad'); end if;
  if p_ms is null or p_ms < fastest[p_track + 1] or p_ms > 1800000 then return json_build_object('ok', false, 'error', 'bad'); end if;
  p_place := least(greatest(coalesce(p_place, 8), 1), 8);
  insert into public.hr_stats (player_id) values (p_id) on conflict (player_id) do nothing;
  select * into r from public.hr_stats where player_id = p_id for update;
  if r.last_at is not null and now() - r.last_at < interval '25 seconds' then
    return json_build_object('ok', false, 'error', 'slow');
  end if;
  update public.hr_stats set
    t0 = case when p_track = 0 and (t0 is null or p_ms < t0) then p_ms else t0 end,
    t1 = case when p_track = 1 and (t1 is null or p_ms < t1) then p_ms else t1 end,
    t2 = case when p_track = 2 and (t2 is null or p_ms < t2) then p_ms else t2 end,
    t3 = case when p_track = 3 and (t3 is null or p_ms < t3) then p_ms else t3 end,
    t4 = case when p_track = 4 and (t4 is null or p_ms < t4) then p_ms else t4 end,
    t5 = case when p_track = 5 and (t5 is null or p_ms < t5) then p_ms else t5 end,
    wins = wins + case when p_place = 1 then 1 else 0 end,
    races = races + 1,
    last_at = now(),
    updated_at = now()
  where player_id = p_id;
  return json_build_object('ok', true);
end $$;

-- the leaderboard: tab is 't0' to 't5' (fastest time on a track) or 'wins' (most wins)
create or replace function public.hr_board(p_tab text, p_limit integer default 50, p_id bigint default null) returns json
language plpgsql stable security definer set search_path = public as $$
declare rows json; me json; total bigint;
begin
  if p_tab is null or p_tab not in ('t0', 't1', 't2', 't3', 't4', 't5', 'wins') then p_tab := 't0'; end if;
  p_limit := least(greatest(coalesce(p_limit, 50), 1), 100);
  with s as (
    select p.id, p.name, p.verified,
      (case p_tab when 't0' then h.t0 when 't1' then h.t1 when 't2' then h.t2 when 't3' then h.t3
                  when 't4' then h.t4 when 't5' then h.t5 else h.wins end)::bigint as v
    from public.hr_stats h join public.pr_players p on p.id = h.player_id
  ), f as (
    select * from s where v is not null and v > 0
  ), ranked as (
    select id, name, verified, v, rank() over (order by case when p_tab = 'wins' then -v else v end) as rank from f
  )
  select
    coalesce((select json_agg(x order by x.rank, x.id) from (
      select rank, id, name, verified, v as value from ranked order by rank, id limit p_limit) x), '[]'::json),
    (select json_build_object('rank', rank, 'value', v) from ranked where id = p_id),
    (select count(*) from f)
  into rows, me, total;
  return json_build_object('tab', p_tab, 'rows', rows, 'me', me, 'total', total);
end $$;

revoke all on function public.hr_submit(bigint, uuid, integer, integer, integer) from public;
revoke all on function public.hr_board(text, integer, bigint) from public;
grant execute on function public.hr_submit(bigint, uuid, integer, integer, integer) to anon, authenticated;
grant execute on function public.hr_board(text, integer, bigint) to anon, authenticated;
