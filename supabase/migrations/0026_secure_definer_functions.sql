-- Keep privileged implementations outside the schemas exposed by PostgREST.
create schema bridge_bakers_private;
revoke all on schema bridge_bakers_private from public, anon, authenticated;
grant usage on schema bridge_bakers_private to authenticated, service_role;

alter function public.approve_user(text, text) set schema bridge_bakers_private;
alter function public.complete_work_order(uuid) set schema bridge_bakers_private;
alter function public.complete_work_order(uuid, jsonb, jsonb) set schema bridge_bakers_private;
alter function public.create_work_order_with_items(jsonb, jsonb) set schema bridge_bakers_private;
alter function public.current_profile_staff_level_id() set schema bridge_bakers_private;
alter function public.delete_item_if_unreferenced(uuid) set schema bridge_bakers_private;
alter function public.set_work_order_item_batch_allocations(uuid, uuid, jsonb) set schema bridge_bakers_private;
alter function public.create_dispatch(jsonb, jsonb) set schema bridge_bakers_private;
alter function public.update_dispatch(uuid, jsonb, jsonb, timestamptz) set schema bridge_bakers_private;
alter function public.delete_dispatch(uuid, timestamptz) set schema bridge_bakers_private;

revoke all on all functions in schema bridge_bakers_private from public, anon, authenticated, authenticator;
grant execute on function
    bridge_bakers_private.approve_user(text, text),
    bridge_bakers_private.complete_work_order(uuid),
    bridge_bakers_private.complete_work_order(uuid, jsonb, jsonb),
    bridge_bakers_private.create_work_order_with_items(jsonb, jsonb),
    bridge_bakers_private.current_profile_staff_level_id(),
    bridge_bakers_private.delete_item_if_unreferenced(uuid),
    bridge_bakers_private.set_work_order_item_batch_allocations(uuid, uuid, jsonb),
    bridge_bakers_private.create_dispatch(jsonb, jsonb),
    bridge_bakers_private.update_dispatch(uuid, jsonb, jsonb, timestamptz),
    bridge_bakers_private.delete_dispatch(uuid, timestamptz)
to authenticated, service_role;

create function public.approve_user(user_email text, role_name text default 'staff')
returns text language sql security invoker set search_path = ''
as $$ select bridge_bakers_private.approve_user($1, $2); $$;

create function public.complete_work_order(p_work_order_id uuid)
returns void language sql security invoker set search_path = ''
as $$ select bridge_bakers_private.complete_work_order($1); $$;

create function public.complete_work_order(p_work_order_id uuid, p_yields jsonb, p_log jsonb)
returns void language sql security invoker set search_path = ''
as $$ select bridge_bakers_private.complete_work_order($1, $2, $3); $$;

create function public.create_work_order_with_items(p_work_order jsonb, p_items jsonb)
returns public.work_orders language sql security invoker set search_path = ''
as $$ select * from bridge_bakers_private.create_work_order_with_items($1, $2); $$;

create function public.current_profile_staff_level_id()
returns uuid language sql security invoker set search_path = ''
as $$ select bridge_bakers_private.current_profile_staff_level_id(); $$;

create function public.delete_item_if_unreferenced(p_item_id uuid)
returns void language sql security invoker set search_path = ''
as $$ select bridge_bakers_private.delete_item_if_unreferenced($1); $$;

create function public.set_work_order_item_batch_allocations(
    p_work_order_item_id uuid, p_child_item_id uuid, p_allocations jsonb
)
returns void language sql security invoker set search_path = ''
as $$ select bridge_bakers_private.set_work_order_item_batch_allocations($1, $2, $3); $$;

create function public.create_dispatch(p_dispatch jsonb, p_batches jsonb)
returns public.dispatches language sql security invoker set search_path = ''
as $$ select * from bridge_bakers_private.create_dispatch($1, $2); $$;

create function public.update_dispatch(
    p_dispatch_id uuid, p_dispatch jsonb, p_batches jsonb, p_expected_updated_at timestamptz
)
returns public.dispatches language sql security invoker set search_path = ''
as $$ select * from bridge_bakers_private.update_dispatch($1, $2, $3, $4); $$;

create function public.delete_dispatch(p_dispatch_id uuid, p_expected_updated_at timestamptz)
returns void language sql security invoker set search_path = ''
as $$ select bridge_bakers_private.delete_dispatch($1, $2); $$;

revoke all on function
    public.approve_user(text, text),
    public.complete_work_order(uuid),
    public.complete_work_order(uuid, jsonb, jsonb),
    public.create_work_order_with_items(jsonb, jsonb),
    public.current_profile_staff_level_id(),
    public.delete_item_if_unreferenced(uuid),
    public.set_work_order_item_batch_allocations(uuid, uuid, jsonb),
    public.create_dispatch(jsonb, jsonb),
    public.update_dispatch(uuid, jsonb, jsonb, timestamptz),
    public.delete_dispatch(uuid, timestamptz)
from public, anon, authenticated, authenticator, service_role;

grant execute on function
    public.approve_user(text, text),
    public.complete_work_order(uuid),
    public.complete_work_order(uuid, jsonb, jsonb),
    public.create_work_order_with_items(jsonb, jsonb),
    public.current_profile_staff_level_id(),
    public.delete_item_if_unreferenced(uuid),
    public.set_work_order_item_batch_allocations(uuid, uuid, jsonb),
    public.create_dispatch(jsonb, jsonb),
    public.update_dispatch(uuid, jsonb, jsonb, timestamptz),
    public.delete_dispatch(uuid, timestamptz)
to authenticated, service_role;

-- These functions are used internally by triggers and must not be callable by clients.
revoke execute on function
    public.handle_work_order_status_change(),
    public.sync_item_stock_from_batches(),
    public.sync_work_order_item_reservations(),
    public.release_work_order_item_materials(uuid),
    public.release_work_order_reservations(uuid),
    public.reserve_work_order_item_materials(uuid, uuid, numeric)
from public, anon, authenticated, authenticator;

notify pgrst, 'reload schema';
