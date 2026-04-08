-- Points Engine migration (Sprint 4)
-- Recreated after workspace cleanup. Provides ledger, tiers, expiry job, and events.
begin;

create table if not exists public.points_tiers (
  id bigserial primary key,
  tier_label text unique not null check (tier_label in ('Bronze','Silver','Gold')),
  min_points integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.set_points_tiers_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_points_tiers_updated_at on public.points_tiers;
create trigger trg_points_tiers_updated_at
before update on public.points_tiers
for each row
execute function public.set_points_tiers_updated_at();

insert into public.points_tiers (tier_label, min_points, is_active)
values
  ('Gold', 750, true),
  ('Silver', 250, true),
  ('Bronze', 0, true)
on conflict (tier_label) do update
set min_points = excluded.min_points,
    is_active = excluded.is_active,
    updated_at = now();

create table if not exists public.points_ledger (
  id bigserial primary key,
  member_id bigint not null,
  change_type text not null check (change_type in ('EARN','PURCHASE','MANUAL_AWARD','REDEEM','GIFT','EXPIRY_DEDUCTION')),
  points_delta integer not null check (points_delta <> 0),
  balance_after integer,
  reason text,
  promotion_campaign_id uuid,
  reward_catalog_id bigint,
  expiry_date timestamptz,
  source text default 'points-engine',
  created_at timestamptz not null default now(),
  idempotency_key text,
  transaction_id text
);

create index if not exists idx_points_ledger_member on public.points_ledger(member_id);
create unique index if not exists idx_points_ledger_idempotency on public.points_ledger(idempotency_key) where idempotency_key is not null;

create table if not exists public.points_expiry_events (
  id bigserial primary key,
  member_id bigint not null,
  points_expired integer not null,
  ledger_entry_id bigint references public.points_ledger(id),
  details jsonb,
  created_at timestamptz not null default now()
);

drop function if exists public.points_run_nightly_expiry();
create or replace function public.points_run_nightly_expiry()
returns void
language plpgsql
as $$
declare r record;
        deducted_id bigint;
begin
  for r in
    select id, member_id, points_delta, expiry_date
    from public.points_ledger
    where expiry_date is not null
      and expiry_date < now()
      and points_delta > 0
  loop
    insert into public.points_ledger(member_id, change_type, points_delta, balance_after, reason, promotion_campaign_id, reward_catalog_id, source, transaction_id, created_at)
    values (r.member_id, 'EXPIRY_DEDUCTION', -abs(r.points_delta), null, 'Points Expired', null, null, 'expiry-job', r.id::text, now())
    returning id into deducted_id;

    insert into public.points_expiry_events(member_id, points_expired, ledger_entry_id, details)
    values (r.member_id, abs(r.points_delta), deducted_id, jsonb_build_object('expired_from', r.id));
  end loop;
end;
$$;

-- Schedule nightly expiry at 02:15 server time (requires pg_cron)
select cron.schedule(
    'points_nightly_expiry',
    '15 2 * * *',
    $$select public.points_run_nightly_expiry();$$
) on conflict do nothing;

commit;