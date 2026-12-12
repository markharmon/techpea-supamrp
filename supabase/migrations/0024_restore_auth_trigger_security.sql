-- These functions need their owner's privileges to maintain profiles and auth metadata.
alter function public.handle_new_user() security definer set search_path = '';
alter function public.sync_user_permission_claim() security definer set search_path = '';
alter function public.current_profile_staff_level_id() security definer set search_path = '';

revoke execute on function public.handle_new_user() from public, anon, authenticated, authenticator, service_role;
revoke execute on function public.sync_user_permission_claim() from public, anon, authenticated, authenticator, service_role;
