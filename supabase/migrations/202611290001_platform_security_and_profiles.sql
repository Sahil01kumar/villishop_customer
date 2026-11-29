-- Review and apply only to the dedicated VilliShop Supabase project.
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path='' as $$
begin
 insert into public.profiles(id,full_name,phone) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''),new.phone) on conflict(id) do update set phone=excluded.phone;
 insert into public.user_roles(user_id,role) values(new.id,'customer') on conflict do nothing;
 return new;
end; $$;
drop trigger if exists on_auth_user_created_villishop on auth.users;
create trigger on_auth_user_created_villishop after insert on auth.users for each row execute procedure public.handle_new_user();
create policy "shop members manage own products" on public.products for all to authenticated using(public.is_shop_member(shop_id) or public.has_role('admin') or public.has_role('super_admin')) with check(public.is_shop_member(shop_id) or public.has_role('admin') or public.has_role('super_admin'));
create policy "shop members manage own inventory" on public.inventory for all to authenticated using(exists(select 1 from public.products p where p.id=product_id and public.is_shop_member(p.shop_id)) or public.has_role('admin') or public.has_role('super_admin')) with check(exists(select 1 from public.products p where p.id=product_id and public.is_shop_member(p.shop_id)) or public.has_role('admin') or public.has_role('super_admin'));
create policy "shop members update own shops" on public.shops for update to authenticated using(public.is_shop_member(id) or public.has_role('admin') or public.has_role('super_admin')) with check(public.is_shop_member(id) or public.has_role('admin') or public.has_role('super_admin'));
create policy "admin manages zones" on public.zones for all to authenticated using(public.has_role('admin') or public.has_role('super_admin')) with check(public.has_role('admin') or public.has_role('super_admin'));
create policy "admin manages categories" on public.categories for all to authenticated using(public.has_role('admin') or public.has_role('super_admin')) with check(public.has_role('admin') or public.has_role('super_admin'));
create policy "admin manages shops" on public.shops for all to authenticated using(public.has_role('admin') or public.has_role('super_admin')) with check(public.has_role('admin') or public.has_role('super_admin'));
create policy "admin manages riders" on public.riders for all to authenticated using(public.has_role('admin') or public.has_role('super_admin')) with check(public.has_role('admin') or public.has_role('super_admin'));
create policy "riders insert own location" on public.rider_locations for insert to authenticated with check(exists(select 1 from public.riders r where r.id=rider_id and r.user_id=(select auth.uid())));
