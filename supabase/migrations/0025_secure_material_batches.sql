-- This unused table has no client access policies. Keep it private by default.
alter table public.material_batches enable row level security;
revoke all on table public.material_batches from public, anon, authenticated;
