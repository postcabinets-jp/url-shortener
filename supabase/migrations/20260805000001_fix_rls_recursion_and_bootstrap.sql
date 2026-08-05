-- ============================================================================
-- 2026-08-05 実DB検証で判明した3つの不具合を修正
--   1. RLS無限再帰: workspace_members のポリシーが自テーブルを参照していた
--      → SECURITY DEFINER 関数に切り出してポリシーから再帰参照を排除
--   2. workspaces INSERT が auth.role() 依存 → auth.uid() ベースに変更
--   3. 作成直後のworkspaceを本人が読めない（RETURNING時点で未メンバー）
--      → created_by 列を追加し SELECT ポリシーに含める＋owner自動登録トリガー
-- 検証: 新規ユーザー登録 → workspace作成 → リンク作成 → 短縮URLリダイレクト
--       まで実プロジェクトで通過確認済み
-- ============================================================================

-- 1. メンバーシップ判定をRLS外に切り出す ---------------------------------------
create or replace function public.auth_workspace_ids()
returns setof uuid language sql stable security definer set search_path = public as $$
  select workspace_id from public.workspace_members where user_id = auth.uid()
$$;

create or replace function public.auth_owned_workspace_ids()
returns setof uuid language sql stable security definer set search_path = public as $$
  select workspace_id from public.workspace_members where user_id = auth.uid() and role = 'owner'
$$;

revoke all on function public.auth_workspace_ids() from public;
revoke all on function public.auth_owned_workspace_ids() from public;
grant execute on function public.auth_workspace_ids() to anon, authenticated;
grant execute on function public.auth_owned_workspace_ids() to anon, authenticated;

-- 2. workspaces: created_by 追加 -----------------------------------------------
alter table public.workspaces
  add column if not exists created_by uuid default auth.uid()
  references auth.users(id) on delete set null;

-- 3. ポリシー再定義（再帰排除） -------------------------------------------------
drop policy if exists workspace_members_select        on public.workspaces;
drop policy if exists workspace_owner_update          on public.workspaces;
drop policy if exists workspace_owner_delete          on public.workspaces;
drop policy if exists workspace_authenticated_insert  on public.workspaces;

create policy workspace_members_select on public.workspaces
  for select using (created_by = auth.uid() or id in (select public.auth_workspace_ids()));
create policy workspace_authenticated_insert on public.workspaces
  for insert with check (auth.uid() is not null);
create policy workspace_owner_update on public.workspaces
  for update using (id in (select public.auth_owned_workspace_ids()));
create policy workspace_owner_delete on public.workspaces
  for delete using (id in (select public.auth_owned_workspace_ids()));

drop policy if exists workspace_members_same_workspace_select on public.workspace_members;
drop policy if exists workspace_members_owner_insert          on public.workspace_members;
drop policy if exists workspace_members_owner_update          on public.workspace_members;
drop policy if exists workspace_members_owner_delete          on public.workspace_members;

create policy workspace_members_same_workspace_select on public.workspace_members
  for select using (workspace_id in (select public.auth_workspace_ids()));
create policy workspace_members_owner_insert on public.workspace_members
  for insert with check (
    workspace_id in (select public.auth_owned_workspace_ids())
    or (user_id = auth.uid() and role = 'owner')
  );
create policy workspace_members_owner_update on public.workspace_members
  for update using (workspace_id in (select public.auth_owned_workspace_ids()));
create policy workspace_members_owner_delete on public.workspace_members
  for delete using (
    workspace_id in (select public.auth_owned_workspace_ids()) and user_id <> auth.uid()
  );

-- 4. workspace作成時にownerを自動登録 -------------------------------------------
create or replace function public.handle_new_workspace()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null then
    insert into public.workspace_members (workspace_id, user_id, role)
    values (new.id, auth.uid(), 'owner')
    on conflict do nothing;
  end if;
  return new;
end $$;

drop trigger if exists on_workspace_created on public.workspaces;
create trigger on_workspace_created after insert on public.workspaces
  for each row execute function public.handle_new_workspace();

-- 5. ロール権限（schema再作成時に既定権限が失われるケースの保険） ----------------
grant usage on schema public to anon, authenticated, service_role;
grant all on all tables    in schema public to anon, authenticated, service_role;
grant all on all sequences in schema public to anon, authenticated, service_role;
grant all on all functions in schema public to anon, authenticated, service_role;
alter default privileges in schema public grant all on tables    to anon, authenticated, service_role;
alter default privileges in schema public grant all on sequences to anon, authenticated, service_role;
alter default privileges in schema public grant all on functions to anon, authenticated, service_role;
