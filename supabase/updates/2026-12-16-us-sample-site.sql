-- ════════════════════════════════════════════════════════════════════
--  One-time update for an EXISTING database: turns the Mumbai/₹ sample content into the
--  US sample (Austin, TX, $ prices, US bridal services, sample review names).
--  Supabase → SQL Editor → paste → Run. Safe to run more than once.
--  A fresh project does not need this: supabase/seed.sql already has the US content.
-- ════════════════════════════════════════════════════════════════════

begin;

-- Address, map, hero line, page title, holidays
update public.site_settings set
  address = '{"line1":"1418 South Congress Ave, Suite 120","line2":"South Congress District","city":"Austin","region":"TX","postalCode":"78704","country":"US"}'::jsonb,
  maps_embed_url = 'https://www.google.com/maps?q=South+Congress+Ave,+Austin,+TX&output=embed',
  maps_link = 'https://maps.google.com/?q=South+Congress+Ave,+Austin,+TX',
  hero = jsonb_set(coalesce(hero, '{}'::jsonb), '{eyebrow}', '"Beauty Studio · Austin, TX"'),
  seo_title = 'Aurelle Beauty Studio — Skin, Hair & Bridal Makeup in Austin, TX',
  holidays = array['2026-11-26', '2026-12-25', '2027-01-01']::date[]
where id = 1;

-- Service prices in USD, US bridal wording
update public.services s set price = v.price
from (values
  ('signature-cut', 85), ('balayage', 250), ('keratin', 300), ('hydra-facial', 175),
  ('brow-lash', 110), ('party-makeup', 150), ('gel-manicure', 55), ('nail-art', 85),
  ('bridal-makeup', 450), ('bridal-trial', 200), ('aroma-massage', 130), ('body-polish', 150)
) as v(slug, price)
where s.slug = v.slug;

update public.services
set description = 'HD airbrush makeup, bridal hairstyling and veil placement by our senior bridal artist.'
where slug = 'bridal-makeup';

-- Package prices in USD, US bridal features
update public.packages set price = 650 where name = 'Radiance';
update public.packages set price = 395 where name = 'Slow Sunday';
update public.packages set
  price = 1800,
  features = array['Bridal trial with senior artist', 'HD airbrush wedding-day makeup', 'Bridal hairstyling & veil placement', 'Bridesmaid makeup add-on available', 'Touch-up kit to take home']::text[]
where name = 'The Aurelle Bride';

-- Sample reviews: US names and Austin neighbourhoods
update public.testimonials t set name = v.new_name, location = v.new_location
from (values
  ('Priya M.', 'Emily R.', 'South Congress'),
  ('Sana K.', 'Sofia K.', 'Zilker'),
  ('Neha D.', 'Hannah D.', 'Hyde Park'),
  ('Aditi S.', 'Maya S.', 'East Austin'),
  ('Kavya R.', 'Jessica L.', 'Mueller')
) as v(old_name, new_name, new_location)
where t.name = v.old_name;

commit;
