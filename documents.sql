begin;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('ma-bulle-documents','ma-bulle-documents',false,15728640,array['application/pdf','image/jpeg','image/png','image/webp','application/msword','application/vnd.openxmlformats-officedocument.wordprocessingml.document','application/vnd.ms-excel','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'])
on conflict(id) do nothing;
create table if not exists public.ma_bulle_documents (
 id uuid primary key default gen_random_uuid(), auteur uuid not null default auth.uid() references auth.users(id), foyer_id uuid not null references public.ma_bulle_foyers(id),
 rubrique text not null check(rubrique in ('Maison','Beauté','Santé','Famille','Budget','Administratif','Véhicules','Vacances','Mes projets','Mes événements','Repas','Courses','Mes stocks')),
 rattachement text not null default '', titre text not null, categorie text not null, notes text not null default '', echeance date, acces text not null default 'personnel' check(acces in ('personnel','parents','foyer')),
 fichier text not null, mime text not null, taille bigint not null check(taille between 1 and 15728640), created_at timestamptz not null default now(),
 check(rubrique <> 'Santé' or acces='personnel'), check(acces <> 'foyer' or rubrique in ('Maison','Repas','Courses','Mes événements'))
);
alter table public.ma_bulle_documents enable row level security;
revoke all on public.ma_bulle_documents from anon, authenticated;
grant select,insert,delete on public.ma_bulle_documents to authenticated;
grant update(titre,categorie,notes,echeance,rattachement) on public.ma_bulle_documents to authenticated;
create policy mb_doc_read on public.ma_bulle_documents for select to authenticated using (auteur=auth.uid() or (acces='parents' and public.ma_bulle_est_admin(foyer_id)) or (acces='foyer' and public.ma_bulle_autorisation(foyer_id,case rubrique when 'Maison' then 'maison' when 'Repas' then 'repas' when 'Courses' then 'courses' when 'Mes événements' then 'evenements' end,false)));
create policy mb_doc_insert on public.ma_bulle_documents for insert to authenticated with check(auteur=auth.uid() and public.ma_bulle_est_membre(foyer_id) and (acces='personnel' or (acces='parents' and public.ma_bulle_est_admin(foyer_id)) or (acces='foyer' and public.ma_bulle_autorisation(foyer_id,case rubrique when 'Maison' then 'maison' when 'Repas' then 'repas' when 'Courses' then 'courses' when 'Mes événements' then 'evenements' end,true))));
create policy mb_doc_update on public.ma_bulle_documents for update to authenticated using(auteur=auth.uid()) with check(auteur=auth.uid());
create policy mb_doc_delete on public.ma_bulle_documents for delete to authenticated using(auteur=auth.uid());
create policy mb_doc_storage_read on storage.objects for select to authenticated using(bucket_id='ma-bulle-documents' and exists(select 1 from public.ma_bulle_documents d where name=d.auteur::text||'/'||d.id::text));
create policy mb_doc_storage_insert on storage.objects for insert to authenticated with check(bucket_id='ma-bulle-documents' and exists(select 1 from public.ma_bulle_documents d where d.auteur=auth.uid() and name=d.auteur::text||'/'||d.id::text));
create policy mb_doc_storage_delete on storage.objects for delete to authenticated using(bucket_id='ma-bulle-documents' and exists(select 1 from public.ma_bulle_documents d where d.auteur=auth.uid() and name=d.auteur::text||'/'||d.id::text));
commit;
