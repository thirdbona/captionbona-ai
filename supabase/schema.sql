-- CaptionBona AI in shared Supabase uyzejyzlwptqivtltxkj. Idempotent.
-- After running: Authentication > URL Configuration add https://captionbona-ai.vercel.app and https://captionbona-ai.vercel.app/**
create table if not exists public.cb_settings(id int primary key check(id=1),premium_price_ngn int not null default 1500,premium_price_usd int not null default 5,free_per_day int not null default 5,updated_at timestamptz default now());
insert into public.cb_settings(id) values(1) on conflict(id) do nothing;
create table if not exists public.cb_profiles(id uuid primary key references auth.users(id) on delete cascade,email text,full_name text,premium_until timestamptz,created_at timestamptz default now(),last_seen_at timestamptz);
create table if not exists public.cb_codes(id uuid primary key default gen_random_uuid(),code text unique not null,duration_days int not null check(duration_days>0),note text,status text not null default 'unused' check(status in ('unused','redeemed','revoked')),redeemed_by uuid references auth.users(id),redeemed_email text,redeemed_at timestamptz,created_at timestamptz default now());
alter table public.cb_settings enable row level security;
alter table public.cb_profiles enable row level security;
alter table public.cb_codes enable row level security;
grant select on public.cb_settings to anon,authenticated;
grant update on public.cb_settings to authenticated;
grant select on public.cb_profiles to authenticated;
grant insert(id,email,full_name,last_seen_at) on public.cb_profiles to authenticated;
grant update(email,full_name,last_seen_at) on public.cb_profiles to authenticated;
grant select,insert,update on public.cb_codes to authenticated;
drop policy if exists cb_settings_read on public.cb_settings;
create policy cb_settings_read on public.cb_settings for select using(true);
drop policy if exists cb_settings_agent on public.cb_settings;
create policy cb_settings_agent on public.cb_settings for update to authenticated using(auth.jwt()->>'email'='umarogunbona@gmail.com') with check(auth.jwt()->>'email'='umarogunbona@gmail.com');
drop policy if exists cb_profiles_select on public.cb_profiles;
create policy cb_profiles_select on public.cb_profiles for select to authenticated using(id=auth.uid() or auth.jwt()->>'email'='umarogunbona@gmail.com');
drop policy if exists cb_profiles_insert on public.cb_profiles;
create policy cb_profiles_insert on public.cb_profiles for insert to authenticated with check(id=auth.uid() or auth.jwt()->>'email'='umarogunbona@gmail.com');
drop policy if exists cb_profiles_update on public.cb_profiles;
create policy cb_profiles_update on public.cb_profiles for update to authenticated using(id=auth.uid() or auth.jwt()->>'email'='umarogunbona@gmail.com') with check(id=auth.uid() or auth.jwt()->>'email'='umarogunbona@gmail.com');
drop policy if exists cb_codes_agent on public.cb_codes;
create policy cb_codes_agent on public.cb_codes for all to authenticated using(auth.jwt()->>'email'='umarogunbona@gmail.com') with check(auth.jwt()->>'email'='umarogunbona@gmail.com');
create or replace function public.cb_redeem_code(p_code text) returns timestamptz language plpgsql security definer set search_path=public as $$
declare c public.cb_codes%rowtype; until timestamptz;
begin
 if auth.uid() is null then raise exception 'Log in first, then enter your code.'; end if;
 select * into c from public.cb_codes where code=upper(trim(p_code)) for update;
 if not found or c.status<>'unused' then raise exception 'That code is not valid or has already been used.'; end if;
 insert into public.cb_profiles(id,email) values(auth.uid(),auth.jwt()->>'email') on conflict(id) do nothing;
 select greatest(now(),coalesce(premium_until,now())) + make_interval(days=>c.duration_days) into until from public.cb_profiles where id=auth.uid();
 update public.cb_profiles set premium_until=until,email=auth.jwt()->>'email',last_seen_at=now() where id=auth.uid();
 update public.cb_codes set status='redeemed',redeemed_by=auth.uid(),redeemed_email=auth.jwt()->>'email',redeemed_at=now() where id=c.id;
 return until;
end $$;
create or replace function public.cb_agent_set_premium(p_user uuid,p_days int) returns timestamptz language plpgsql security definer set search_path=public as $$
declare until timestamptz;
begin
 if auth.jwt()->>'email'<>'umarogunbona@gmail.com' then raise exception 'Agent only.'; end if;
 if p_days<=0 then update public.cb_profiles set premium_until=null where id=p_user; return null; end if;
 select greatest(now(),coalesce(premium_until,now())) + make_interval(days=>p_days) into until from public.cb_profiles where id=p_user;
 update public.cb_profiles set premium_until=until where id=p_user;
 return until;
end $$;
revoke all on function public.cb_redeem_code(text) from public;
revoke all on function public.cb_agent_set_premium(uuid,int) from public;
grant execute on function public.cb_redeem_code(text) to authenticated;
grant execute on function public.cb_agent_set_premium(uuid,int) to authenticated;
select (select count(*) from public.cb_settings) settings,(select count(*) from public.cb_profiles) profiles,(select count(*) from public.cb_codes) codes;
alter table public.cb_settings add column if not exists free_captions_per_day int not null default 5;
alter table public.cb_settings add column if not exists free_names_per_day int not null default 5;
alter table public.cb_settings add column if not exists premium_captions_per_day int not null default 0;
alter table public.cb_settings add column if not exists premium_names_per_day int not null default 0;
alter table public.cb_settings add column if not exists paystack_public_key text;
alter table public.cb_settings add column if not exists paystack_enabled boolean not null default false;
alter table public.cb_settings add column if not exists ai_provider text;
alter table public.cb_settings add column if not exists ai_model text;
alter table public.cb_settings add column if not exists referral_reward_days int not null default 0;
alter table public.cb_settings add column if not exists digital_pack_url text default 'https://thirdbona-digital.vercel.app';
