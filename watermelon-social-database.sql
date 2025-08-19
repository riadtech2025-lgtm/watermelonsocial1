-- Users টেবিল (Supabase Auth এর সাথে লিঙ্কড)
create table profiles (
  id uuid references auth.users on delete cascade not null primary key,
  username text unique,
  full_name text,
  avatar_url text,
  bio text,
  created_at timestamp with time zone default now()
);

-- Posts টেবিল
create table posts (
  id bigint generated always as identity primary key,
  user_id uuid references profiles(id) on delete cascade not null,
  content text,
  media_url text,
  created_at timestamp with time zone default now()
);

-- Comments টেবিল
create table comments (
  id bigint generated always as identity primary key,
  post_id bigint references posts(id) on delete cascade not null,
  user_id uuid references profiles(id) on delete cascade not null,
  parent_id bigint references comments(id) on delete cascade,
  content text,
  created_at timestamp with time zone default now()
);

-- Likes টেবিল
create table likes (
  id bigint generated always as identity primary key,
  post_id bigint references posts(id) on delete cascade not null,
  user_id uuid references profiles(id) on delete cascade not null,
  created_at timestamp with time zone default now(),
  unique(post_id, user_id)
);

-- Follows টেবিল
create table follows (
  id bigint generated always as identity primary key,
  follower_id uuid references profiles(id) on delete cascade not null,
  following_id uuid references profiles(id) on delete cascade not null,
  created_at timestamp with time zone default now(),
  unique(follower_id, following_id)
);

-- Messages (DM)
create table messages (
  id bigint generated always as identity primary key,
  sender_id uuid references profiles(id) on delete cascade not null,
  receiver_id uuid references profiles(id) on delete cascade not null,
  content text,
  created_at timestamp with time zone default now()
);

-- Notifications
create table notifications (
  id bigint generated always as identity primary key,
  user_id uuid references profiles(id) on delete cascade not null,
  type text check (type in ('like','comment','follow','message','boost')),
  ref_id bigint,
  seen boolean default false,
  created_at timestamp with time zone default now()
);

-- Ads Slot
create table ads (
  id bigint generated always as identity primary key,
  title text,
  image_url text,
  link_url text,
  created_at timestamp with time zone default now()
);

-- Boost System (Stripe Payments)
create table boosts (
  id bigint generated always as identity primary key,
  post_id bigint references posts(id) on delete cascade not null,
  user_id uuid references profiles(id) on delete cascade not null,
  stripe_session text,
  active boolean default false,
  created_at timestamp with time zone default now()
);

-- ✅ RLS (Row Level Security) চালু করা
alter table profiles enable row level security;
alter table posts enable row level security;
alter table comments enable row level security;
alter table likes enable row level security;
alter table follows enable row level security;
alter table messages enable row level security;
alter table notifications enable row level security;
alter table ads enable row level security;
alter table boosts enable row level security;

-- Policies
create policy "Users can view all profiles"
  on profiles for select using (true);

create policy "Users can update own profile"
  on profiles for update using (auth.uid() = id);

create policy "Users can insert own profile"
  on profiles for insert with check (auth.uid() = id);

create policy "Users can view all posts"
  on posts for select using (true);

create policy "Users can insert posts"
  on posts for insert with check (auth.uid() = user_id);

create policy "Users can update own posts"
  on posts for update using (auth.uid() = user_id);

create policy "Users can delete own posts"
  on posts for delete using (auth.uid() = user_id);

create policy "Users can view comments"
  on comments for select using (true);

create policy "Users can insert comments"
  on comments for insert with check (auth.uid() = user_id);

create policy "Users can view likes"
  on likes for select using (true);

create policy "Users can insert likes"
  on likes for insert with check (auth.uid() = user_id);

create policy "Users can view follows"
  on follows for select using (true);

create policy "Users can insert follows"
  on follows for insert with check (auth.uid() = follower_id);

create policy "Users can view own messages"
  on messages for select using (auth.uid() = sender_id or auth.uid() = receiver_id);

create policy "Users can send messages"
  on messages for insert with check (auth.uid() = sender_id);

create policy "Users can view own notifications"
  on notifications for select using (auth.uid() = user_id);

create policy "Users can view ads"
  on ads for select using (true);

create policy "Users can view boosts"
  on boosts for select using (true);

create policy "Users can insert boosts"
  on boosts for insert with check (auth.uid() = user_id);
