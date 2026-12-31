-- 由 tune.sh 调用，变量来自 .env。针对 munique/openmu:0.10.1 的 Season 6 数据。

set client_min_messages = warning;
create schema if not exists mu_kit;
create extension if not exists pgcrypto schema mu_kit;

-- 记住 OpenMU 自带的测试账号，改名后仍能找到
create table if not exists mu_kit.account (id uuid primary key, is_gm boolean not null);
insert into mu_kit.account
select "Id", "LoginName" = 'testgm'
from data."Account"
where not exists (select from mu_kit.account)
  and "LoginName" in ('testgm', 'testgm2', 'testunlock', 'test300', 'test400',
                      'quest1', 'quest2', 'quest3', 'ancient', 'socket',
                      'test0', 'test1', 'test2', 'test3', 'test4',
                      'test5', 'test6', 'test7', 'test8', 'test9');

-- 自带账号的默认密码等于用户名，全部换成 GM_PASSWORD
update data."Account" a
set "PasswordHash" = mu_kit.crypt(:'gm_password', mu_kit.gen_salt('bf', 11))
from mu_kit.account k
where a."Id" = k.id;

update data."Account" a
set "LoginName" = :'gm_account'
from mu_kit.account k
where a."Id" = k.id and k.is_gm and a."LoginName" <> :'gm_account';

-- 经验
update config."GameConfiguration"
set "ExperienceRate" = :exp, "MasterExperienceRate" = :master_exp;

-- 全地图通用的宝石、卓越掉落组
update config."DropItemGroup" set "Chance" = :jewel
where "Id" = '00000200-0004-0000-0000-000000000000';
update config."DropItemGroup" set "Chance" = :excellent
where "Id" = '00000200-0003-0000-0000-000000000000';

-- 默认关闭的 GM 命令（只有 GM 账号能用）
update config."PlugInConfiguration" set "IsActive" = true
where "TypeId" in (
  '4BE779C9-E6B6-47F2-BC23-2E71D82A6C1D', -- /setlevel
  'E401CA16-7827-495B-9DD0-EABDFF39901E', -- /setmasterlevel
  '50EF670A-DF7A-4FEE-8E42-7C7A18A68941', -- /setleveluppoints
  '69AC0B9E-1063-448E-ABD6-C5837A1E8A4B', -- /setmasterleveluppoints
  '00AA4F0E-911D-49FE-8D88-114C7496D383', -- /setmoney
  'D074E8AB-9D6E-49A4-956F-1F4818188AF1', -- /set
  '47A8644C-B6C5-439E-BAB0-C1A7AE72691C', -- /setresets
  -- 所有玩家可用的加点命令
  '21B15D95-BA2F-40A3-AB7D-8BD886FAEAE5', -- /addstr
  '43156A52-03EE-42C0-88BF-CA9665DC8E1E', -- /addagi
  '370CE86C-E382-4E0F-93F4-AD75FA079129', -- /addvit
  'A597B6E7-9395-4CF4-8439-A1D60134B63E', -- /addene
  'EFE421FB-BE79-4656-AF39-D22A105D1455'  -- /addcmd
);

-- 转生系统
update config."PlugInConfiguration" set "IsActive" = :'reset_active'
where "TypeId" = '6A9D585D-79D7-4674-B6EA-7E87392FA501';

-- 机器人。用文本替换，保留服务端要求排在最前面的 "$id"
update config."PlugInConfiguration"
set "CustomConfiguration" = regexp_replace(
      regexp_replace("CustomConfiguration",
        '"Enabled": (true|false)',
        '"Enabled": ' || case when :bots > 0 then 'true' else 'false' end),
      '"NumberOfAccounts": \d+', '"NumberOfAccounts": ' || :bots)
where "TypeId" = '6F3A2B91-7C4E-4D88-9A1F-2E5C0B7A4D63';
