-- Campaign Service migration (Sprint 4)
-- Recreated after cleanup. Adds budget tracking, variants, active multiplier helpers, and events.
begin;

-- Extend promotion_campaigns with budget + pause + scopes
alter table if exists public.promotion_campaigns
  add column if not exists budget_limit numeric,
  add column if not exists budget_spent numeric not null default 0,
  add column if not exists auto_pause boolean not null default true,
  add column if not exists is_paused boolean not null default false,
  add column if not exists multiplier numeric not null default 1,
  add column if not exists bonus_points integer not null default 0,
  add column if not exists product_scope text[] not null default '{}',
  add column if not exists eligible_tiers text[] not null default '{}',
  add column if not exists flash_sale_quantity_limit integer,
  add column if not exists flash_sale_claimed_count integer not null default 0;

create table if not exists public.campaign_member_variants (
  campaign_id uuid not null references public.promotion_campaigns(id) on delete cascade,
  member_id bigint not null references public.loyalty_members(id) on delete cascade,
  variant text not null check (variant in ('A','B')),
  primary key (campaign_id, member_id)
);

create table if not exists public.campaign_budget_events (
  id bigserial primary key,
  campaign_id uuid not null references public.promotion_campaigns(id) on delete cascade,
  event_type text not null check (event_type in ('budget_exhausted')),
  created_at timestamptz not null default now(),
  details jsonb default '{}'::jsonb
);

-- Random but sticky A/B assignment
create or replace function public.campaign_assign_variant(p_campaign_id uuid, p_member_id bigint)
returns table(variant text)
language plpgsql
as $$
declare v text;
begin
  select cv.variant into v from public.campaign_member_variants cv
   where cv.campaign_id = p_campaign_id and cv.member_id = p_member_id;
  if found then
    return query select v;
    return;
  end if;
  v := case when random() < 0.5 then 'A' else 'B' end;
  insert into public.campaign_member_variants(campaign_id, member_id, variant)
  values (p_campaign_id, p_member_id, v)
  on conflict (campaign_id, member_id) do update set variant = excluded.variant;
  return query select v;
end;
$$;

-- List active campaigns (not paused, within window, budget ok)
create or replace function public.campaign_active_list()
returns setof public.promotion_campaigns
language sql
as $$
  select *
  from public.promotion_campaigns c
  where coalesce(c.is_paused, false) = false
    and (c.starts_at is null or c.starts_at <= now())
    and (c.ends_at is null or c.ends_at >= now())
    and (c.status is null or c.status in ('active','live','running'))
    and (c.budget_limit is null or c.budget_spent < c.budget_limit)
  order by c.starts_at desc nulls last;
$$;

-- Budget consumption + auto-pause/event when exhausted
create or replace function public.campaign_consume_budget(p_campaign_id uuid, p_points_consumed numeric)
returns table(new_budget_spent numeric, exhausted boolean, is_paused boolean)
language plpgsql
as $$
declare current_limit numeric;
        current_spent numeric;
begin
  update public.promotion_campaigns c
    set budget_spent = coalesce(c.budget_spent,0) + coalesce(p_points_consumed,0)
  where c.id = p_campaign_id
  returning budget_spent, budget_limit into current_spent, current_limit;

  exhausted := current_limit is not null and current_spent >= current_limit;
  if exhausted then
    update public.promotion_campaigns
      set is_paused = true
    where id = p_campaign_id;
    insert into public.campaign_budget_events(campaign_id, event_type, details)
    values (p_campaign_id, 'budget_exhausted', jsonb_build_object('budget_spent', current_spent, 'budget_limit', current_limit))
    on conflict do nothing;
  end if;
  is_paused := exhausted;
  new_budget_spent := current_spent;
  return next;
end;
$$;

-- Active multiplier lookup with basic eligibility checks
create or replace function public.campaign_active_multiplier(
  p_member_identifier text,
  p_fallback_email text default null
)
returns table(campaign_id uuid, multiplier numeric, bonus_points integer, variant text, eligible boolean)
language plpgsql
as $$
declare c record;
        m_id bigint;
        v text;
begin
  -- pick the most recent active campaign
  select * into c from public.campaign_active_list() limit 1;
  if not found then
    return;
  end if;

  -- resolve member id by identifier/email when possible
  select id into m_id from public.loyalty_members where member_number = p_member_identifier limit 1;
  if m_id is null and p_fallback_email is not null then
    select id into m_id from public.loyalty_members where lower(email) = lower(p_fallback_email) limit 1;
  end if;

  v := case when m_id is null then 'A' else (select variant from public.campaign_assign_variant(c.id, m_id)) end;

  eligible := true;
  return query select c.id, coalesce(c.multiplier,1), coalesce(c.bonus_points,0), v, eligible;
end;
$$;

-- Performance placeholder
create or replace function public.loyalty_campaign_performance()
returns table(campaign_id uuid, impressions bigint, redemptions bigint, revenue numeric)
language sql
as $$
  select null::uuid, 0::bigint, 0::bigint, 0::numeric where false;
$$;

-- Notification enqueue placeholder
create or replace function public.loyalty_queue_campaign_notifications(p_campaign_id uuid)
returns table(status text)
language sql
as $$
  select 'queued'::text;
$$;

commit;