-- Barbers can promote a client. Direct role edits stay blocked.

CREATE OR REPLACE FUNCTION public.protect_user_role()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF auth.role() IN ('authenticated', 'anon')
     AND NEW.role IS DISTINCT FROM OLD.role
     AND current_setting('app.allow_role_change', true) IS DISTINCT FROM 'on' THEN
    NEW.role := OLD.role;
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.protect_user_role() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.protect_user_role() FROM anon, authenticated;

CREATE OR REPLACE FUNCTION private.promote_client_to_barber(p_user_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF auth.uid() IS NULL
     OR private.current_user_role() IS DISTINCT FROM 'barber' THEN
    RAISE EXCEPTION 'Não autorizado';
  END IF;

  IF p_user_id IS NULL OR p_user_id = auth.uid() THEN
    RAISE EXCEPTION 'Não autorizado';
  END IF;

  PERFORM set_config('app.allow_role_change', 'on', true);

  UPDATE public.users
  SET role = 'barber',
      is_active = true
  WHERE id = p_user_id
    AND role = 'client';

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Cliente não encontrado';
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION private.promote_client_to_barber(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION private.promote_client_to_barber(uuid) FROM anon;
GRANT EXECUTE ON FUNCTION private.promote_client_to_barber(uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.promote_client_to_barber(p_user_id uuid)
RETURNS void
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
BEGIN
  PERFORM private.promote_client_to_barber(p_user_id);
END;
$$;

REVOKE ALL ON FUNCTION public.promote_client_to_barber(uuid) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.promote_client_to_barber(uuid) FROM anon;
GRANT EXECUTE ON FUNCTION public.promote_client_to_barber(uuid) TO authenticated;
