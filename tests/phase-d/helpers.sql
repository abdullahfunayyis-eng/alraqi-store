-- دوال مساعدة للاختبار (مؤقتة، داخل الجلسة فقط)
create function pg_temp.expect_error(sql text, needle text) returns void language plpgsql as $$
begin
  begin execute sql; exception when others then
    if position(needle in sqlerrm) = 0 then raise exception 'FAIL: % → خطأ غير متوقع: %', left(sql, 120), sqlerrm; end if;
    raise notice 'ok (رُفض: %): %', needle, left(sql, 90); return;
  end;
  raise exception 'FAIL: كان يجب أن يُرفض (%): %', needle, left(sql, 120);
end $$;
create function pg_temp.ok(cond boolean, label text) returns void language plpgsql as $$
begin if cond is not true then raise exception 'FAIL: %', label; end if; raise notice 'ok: %', label; end $$;
create function pg_temp.order(p jsonb) returns jsonb language sql as $$ select public.create_order(p) $$;
grant execute on function pg_temp.expect_error(text, text), pg_temp.ok(boolean, text), pg_temp.order(jsonb) to anon, authenticated;
