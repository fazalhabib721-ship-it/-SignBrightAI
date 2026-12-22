create table if not exists public.signs (label text primary key, english_text text not null, urdu_text text not null);
create table if not exists public.recognition_history (
 id bigint generated always as identity primary key,
 user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
 label text not null references public.signs(label),
 confidence double precision not null check (confidence between 0 and 1),
 recognized_at timestamptz not null default now()
);
alter table public.signs enable row level security;
alter table public.recognition_history enable row level security;
grant select on public.signs to authenticated;
grant select, insert, delete on public.recognition_history to authenticated;
grant usage, select on sequence public.recognition_history_id_seq to authenticated;
drop policy if exists signs_read on public.signs;
create policy signs_read on public.signs for select to authenticated using (true);
drop policy if exists history_read on public.recognition_history;
create policy history_read on public.recognition_history for select to authenticated using (auth.uid() = user_id);
drop policy if exists history_insert on public.recognition_history;
create policy history_insert on public.recognition_history for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists history_delete on public.recognition_history;
create policy history_delete on public.recognition_history for delete to authenticated using (auth.uid() = user_id);
insert into public.signs(label,english_text,urdu_text) values
('hello','Hello','ہیلو'),
('assalam-o-alaikum','Assalam-o-Alaikum','السلام علیکم'),
('thankyou','Thank you','شکریہ'),
('goodbye','Goodbye','خدا حافظ'),
('water','Water','پانی'),
('help','Help','مدد'),
('hungry','Hungry','بھوکا'),
('doctor','Doctor','ڈاکٹر'),
('come','Come','آؤ'),
('give','Give','دو'),
('need','Need','ضرورت'),
('want','Want','چاہنا'),
('where','Where','کہاں'),
('who','Who','کون'),
('you','You','آپ'),
('excuseme','Excuse me','معاف کیجیے'),
('bring','Bring','لاؤ'),
('nothing','Nothing','کچھ نہیں'),
('goodmorning','Good morning','صبح بخیر'),
('welldone','Well done','شاباش'),
('we','We','ہم'),
('mine','Mine','میرا'),
('door','Door','دروازہ'),
('mobile_phone','Mobile phone','موبائل فون'),
('donttouch','Do not touch','مت چھوئیں') on conflict(label) do update set english_text=excluded.english_text, urdu_text=excluded.urdu_text;

alter table public.recognition_history add column if not exists source text not null default 'live_camera' check (source in ('live_camera','recorded_demo'));
