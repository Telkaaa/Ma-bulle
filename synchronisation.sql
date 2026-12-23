begin;
create table if not exists public.ma_bulle_sync_prive (
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 cle text not null check(length(cle)<=250),
 contenu text not null check(octet_length(contenu)<=4000000),
 version bigint not null default 1,
 primary key(user_id,cle)
);
alter table public.ma_bulle_sync_prive enable row level security;
revoke all on public.ma_bulle_sync_prive from anon, authenticated;
grant select,insert,update on public.ma_bulle_sync_prive to authenticated;
drop policy if exists sync_prive_own on public.ma_bulle_sync_prive;
create policy sync_prive_own on public.ma_bulle_sync_prive for all to authenticated using (user_id=auth.uid()) with check (user_id=auth.uid());
create or replace function public.ma_bulle_sync_ecrire(p_cle text,p_contenu text,p_version bigint) returns boolean language plpgsql security invoker set search_path=public as $$
begin
 if auth.uid() is null then return false; end if;
 if p_version=0 then
 insert into public.ma_bulle_sync_prive(cle,contenu) values(p_cle,p_contenu) on conflict do nothing;
 else
 update public.ma_bulle_sync_prive set contenu=p_contenu,version=version+1 where user_id=auth.uid() and cle=p_cle and version=p_version;
 end if;
 return found;
end; $$;
revoke all on function public.ma_bulle_sync_ecrire(text,text,bigint) from public,anon;
grant execute on function public.ma_bulle_sync_ecrire(text,text,bigint) to authenticated;
commit;
