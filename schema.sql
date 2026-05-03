-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- Profiles table (extends auth.users)
create table profiles (
  id uuid references auth.users on delete cascade primary key,
  role text check (role in ('dj', 'promoter')) not null,
  name text not null,
  username text unique not null,
  bio text,
  location text,
  genres text[],
  instagram text,
  soundcloud text,
  avatar_url text,
  open_to_bookings boolean default true,
  created_at timestamp with time zone default now()
);

-- Mixes table
create table mixes (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references profiles(id) on delete cascade not null,
  title text not null,
  description text,
  audio_url text not null,
  duration integer,
  genre text,
  plays integer default 0,
  created_at timestamp with time zone default now()
);

-- Feedback table
create table feedback (
  id uuid default uuid_generate_v4() primary key,
  mix_id uuid references mixes(id) on delete cascade not null,
  user_id uuid references profiles(id) on delete cascade not null,
  rating integer check (rating between 1 and 5) not null,
  comment text,
  created_at timestamp with time zone default now(),
  unique(mix_id, user_id)
);

-- Booking opportunities table
create table bookings (
  id uuid default uuid_generate_v4() primary key,
  promoter_id uuid references profiles(id) on delete cascade not null,
  title text not null,
  description text,
  venue text not null,
  location text not null,
  date text,
  genres text[],
  fee text,
  created_at timestamp with time zone default now()
);

-- Messages table
create table messages (
  id uuid default uuid_generate_v4() primary key,
  from_id uuid references profiles(id) on delete cascade not null,
  to_id uuid references profiles(id) on delete cascade not null,
  content text not null,
  read boolean default false,
  created_at timestamp with time zone default now()
);

-- Enable Row Level Security
alter table profiles enable row level security;
alter table mixes enable row level security;
alter table feedback enable row level security;
alter table bookings enable row level security;
alter table messages enable row level security;

-- Profiles policies
create policy "Profiles are viewable by everyone" on profiles for select using (true);
create policy "Users can insert their own profile" on profiles for insert with check (auth.uid() = id);
create policy "Users can update their own profile" on profiles for update using (auth.uid() = id);

-- Mixes policies
create policy "Mixes are viewable by everyone" on mixes for select using (true);
create policy "DJs can insert their own mixes" on mixes for insert with check (auth.uid() = user_id);
create policy "DJs can update their own mixes" on mixes for update using (auth.uid() = user_id);
create policy "DJs can delete their own mixes" on mixes for delete using (auth.uid() = user_id);

-- Feedback policies
create policy "Feedback is viewable by everyone" on feedback for select using (true);
create policy "Authenticated users can insert feedback" on feedback for insert with check (auth.uid() = user_id);
create policy "Users can update their own feedback" on feedback for update using (auth.uid() = user_id);

-- Bookings policies
create policy "Bookings are viewable by everyone" on bookings for select using (true);
create policy "Promoters can insert bookings" on bookings for insert with check (auth.uid() = promoter_id);
create policy "Promoters can update their bookings" on bookings for update using (auth.uid() = promoter_id);
create policy "Promoters can delete their bookings" on bookings for delete using (auth.uid() = promoter_id);

-- Messages policies
create policy "Users can view their own messages" on messages for select using (auth.uid() = from_id or auth.uid() = to_id);
create policy "Authenticated users can send messages" on messages for insert with check (auth.uid() = from_id);
create policy "Users can mark messages as read" on messages for update using (auth.uid() = to_id);

-- Storage buckets
insert into storage.buckets (id, name, public) values ('mixes', 'mixes', true);
insert into storage.buckets (id, name, public) values ('avatars', 'avatars', true);

-- Storage policies
create policy "Anyone can view mixes" on storage.objects for select using (bucket_id = 'mixes');
create policy "Authenticated users can upload mixes" on storage.objects for insert with check (bucket_id = 'mixes' and auth.role() = 'authenticated');
create policy "Anyone can view avatars" on storage.objects for select using (bucket_id = 'avatars');
create policy "Authenticated users can upload avatars" on storage.objects for insert with check (bucket_id = 'avatars' and auth.role() = 'authenticated');
