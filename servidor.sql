-- Clasificación de Marea. Pegar entero en Supabase > SQL Editor y ejecutar una vez.
create table public.marea_puntos (
  dia date not null,
  grupo text not null check (char_length(grupo) between 1 and 16),
  jugador text not null check (char_length(jugador) = 32),
  nombre text not null check (char_length(nombre) between 1 and 16),
  puntos int not null check (puntos between 0 and 100000),
  jefes int not null check (jefes between 0 and 3),
  primary key (dia, grupo, jugador)
);
-- Nadie toca la tabla directamente: solo a través de las dos funciones.
alter table public.marea_puntos enable row level security;
revoke all on public.marea_puntos from anon, authenticated;

create function public.marea_enviar(p_dia date, p_grupo text, p_jugador text, p_nombre text, p_puntos int, p_jefes int)
returns void language sql security definer set search_path = '' as $$
  insert into public.marea_puntos values (p_dia, p_grupo, p_jugador, p_nombre, p_puntos, p_jefes)
  on conflict (dia, grupo, jugador) do update
    set nombre = excluded.nombre, puntos = excluded.puntos, jefes = excluded.jefes;
$$;

-- No devuelve el identificador de cada jugador, para que nadie pueda pisar el de otro.
create function public.marea_tabla(p_dia date, p_grupo text)
returns table (nombre text, puntos int, jefes int) language sql security definer set search_path = '' as $$
  select nombre, puntos, jefes from public.marea_puntos
  where dia = p_dia and grupo = p_grupo order by puntos desc limit 100;
$$;

grant execute on function public.marea_enviar, public.marea_tabla to anon;
