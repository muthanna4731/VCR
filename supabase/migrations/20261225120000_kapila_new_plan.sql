-- Kapila Weekend Villa: replace the old 42-plot plan with the revised 35-plot plan
-- (drawing dated 29-10-2026, poster 5.0). Run once, in the Supabase SQL editor.
--
-- Order: 1) https://vcrdevelopers.in/images/kapila-site-plan.webp must already load,
-- 2) run this, 3) deploy the site again so the prerendered pages pick up the new plots.
--
-- Nothing is deleted. The 42 old plots, with their payment plans, documents and
-- enquiries, move to an unpublished layout ("old plan") that only signed-in users see.
--
-- Status: the plots were redrawn, so old sold plots 8, 9, 25 and 35 have no exact match.
-- Every new plot that may cover one of them starts as 'blocked' (11, 12, 17, 18, 19, 21,
-- 29, 30) until staff confirm it. Plot 24 is the clubhouse and is also 'blocked'.
-- Sizes: guntas on the drawing x 1,089 sq ft. Plots 30-35 use the written dimensions,
-- because those give about 3.5 guntas and not the 5.25-5.40 on the label.
-- Prices: 0 = not shown on the site; the new plan has no prices.

begin;

do $$
declare
  v_layout  uuid;
  v_archive uuid;
  v_moved   int;
begin
  select id into v_layout from public.site_layouts where slug = 'kapilla-weekend-villa' for update;
  if v_layout is null then
    raise exception 'Layout kapilla-weekend-villa not found';
  end if;
  if exists (select 1 from public.site_layouts where slug = 'kapilla-weekend-villa-old-plan') then
    raise exception 'The new Kapila plan is already applied';
  end if;

  -- The blocked list below only allows for old plots 8, 9, 25 and 35.
  if exists (
    select 1 from public.plots p
    where p.layout_id = v_layout
      and p.plot_number not in ('8', '9', '25', '35')
      and (p.status in ('negotiation', 'booked', 'sold')
           or exists (select 1 from public.payment_plans pp where pp.plot_id = p.id))
  ) then
    raise exception 'Another old plot is booked, sold or has a payment plan: update the blocked list first';
  end if;

  insert into public.site_layouts (city_id, name, slug, description, layout_image_url, address, is_published)
  select city_id, 'Kapila Weekend Villa (old plan)', 'kapilla-weekend-villa-old-plan',
         'Old 42-plot plan, replaced in December 2026. Kept for buyer and payment records.',
         layout_image_url, address, false
  from public.site_layouts where id = v_layout
  returning id into v_archive;

  update public.plots set layout_id = v_archive where layout_id = v_layout;
  get diagnostics v_moved = row_count;
  if v_moved <> 42 then
    raise exception 'Expected 42 old plots, found %', v_moved;
  end if;
  update public.plot_overlays set layout_id = v_archive where layout_id = v_layout;
  -- Records about one old plot follow it; layout-wide ones stay with the live layout.
  update public.enquiries set layout_id = v_archive
  where layout_id = v_layout and plot_id in (select id from public.plots where layout_id = v_archive);
  update public.documents set layout_id = v_archive
  where layout_id = v_layout and plot_id in (select id from public.plots where layout_id = v_archive);

  create temp table new_plan (
    plot_number text, dimensions text, dimension_sqft int, facing text, status text,
    corner_plot boolean, road_width text, coordinates jsonb, label_position jsonb
  ) on commit drop;

  insert into new_plan values
    ('1', '90x69.5', 6262, 'North-East', 'available', true, '50', '[{"x":66.29,"y":26.95},{"x":63.37,"y":27.77},{"x":59.46,"y":31.06},{"x":59.49,"y":31.42},{"x":66.29,"y":31.14}]'::jsonb, '{"x":63.7,"y":29.62}'::jsonb),
    ('2', '55x104', 5717, 'East', 'available', false, '50', '[{"x":66.29,"y":33.71},{"x":66.29,"y":31.14},{"x":59.49,"y":31.42},{"x":59.69,"y":33.98}]'::jsonb, '{"x":62.94,"y":32.55}'::jsonb),
    ('3', '55.5x104.5', 5717, 'East', 'available', false, '50', '[{"x":66.74,"y":36.28},{"x":66.29,"y":33.71},{"x":59.69,"y":33.98},{"x":59.9,"y":36.55}]'::jsonb, '{"x":63.16,"y":35.14}'::jsonb),
    ('4', '54.5x109', 5990, 'East', 'available', false, '50', '[{"x":67.27,"y":38.79},{"x":66.74,"y":36.28},{"x":59.9,"y":36.55},{"x":60.1,"y":39.08}]'::jsonb, '{"x":63.51,"y":37.68}'::jsonb),
    ('5', '55x114', 6262, 'South-East', 'available', true, '50', '[{"x":60.31,"y":41.63},{"x":67.8,"y":41.32},{"x":67.27,"y":38.79},{"x":60.1,"y":39.08}]'::jsonb, '{"x":63.87,"y":40.21}'::jsonb),
    ('6', '68.5x95.5', 6534, 'North-West', 'available', false, '30', '[{"x":59.46,"y":31.06},{"x":56.41,"y":33.63},{"x":56.23,"y":35.22},{"x":55.63,"y":37.84},{"x":59.99,"y":37.67}]'::jsonb, '{"x":58.06,"y":35.15}'::jsonb),
    ('7', '77.5x86.5', 6534, 'South', 'available', false, '40', '[{"x":54.73,"y":41.86},{"x":60.31,"y":41.63},{"x":59.99,"y":37.67},{"x":55.63,"y":37.84}]'::jsonb, '{"x":57.66,"y":39.83}'::jsonb),
    ('8', '66.5x105', 7078, 'North', 'available', false, '40', '[{"x":57.83,"y":43.59},{"x":54.3,"y":43.74},{"x":53.2,"y":48.62},{"x":58.21,"y":48.42}]'::jsonb, '{"x":55.87,"y":46.23}'::jsonb),
    ('9', '65.5x104', 6806, 'North', 'available', false, '40', '[{"x":62.05,"y":43.42},{"x":57.83,"y":43.59},{"x":58.21,"y":48.42},{"x":62.43,"y":48.24}]'::jsonb, '{"x":60.13,"y":45.92}'::jsonb),
    ('10', '60x98.5', 5990, 'North-East', 'available', true, '50', '[{"x":68.19,"y":43.17},{"x":62.05,"y":43.42},{"x":62.27,"y":46.21},{"x":68.77,"y":45.94}]'::jsonb, '{"x":65.32,"y":44.7}'::jsonb),
    ('11', '60x104', 6262, 'East', 'blocked', false, '50', '[{"x":69.35,"y":48.71},{"x":68.77,"y":45.94},{"x":62.27,"y":46.21},{"x":62.49,"y":49.0}]'::jsonb, '{"x":65.72,"y":47.48}'::jsonb),
    ('12', '60x109.5', 6534, 'South-East', 'blocked', true, '50', '[{"x":62.71,"y":51.78},{"x":69.93,"y":51.49},{"x":69.35,"y":48.71},{"x":62.49,"y":49.0}]'::jsonb, '{"x":66.12,"y":50.26}'::jsonb),
    ('13', '79x76.5', 5990, 'South', 'available', false, '40', '[{"x":57.65,"y":51.99},{"x":62.71,"y":51.78},{"x":62.43,"y":48.24},{"x":57.37,"y":48.45}]'::jsonb, '{"x":60.04,"y":50.12}'::jsonb),
    ('14', '74.5x77.5', 5717, 'South', 'available', false, '40', '[{"x":52.25,"y":52.21},{"x":57.65,"y":51.99},{"x":57.37,"y":48.45},{"x":53.2,"y":48.62}]'::jsonb, '{"x":55.11,"y":50.4}'::jsonb),
    ('15', '61.5x98', 5990, 'North', 'available', false, '40', '[{"x":54.9,"y":53.97},{"x":51.74,"y":54.1},{"x":50.51,"y":58.63},{"x":55.26,"y":58.44}]'::jsonb, '{"x":53.09,"y":56.44}'::jsonb),
    ('16', '60x96', 5717, 'North', 'available', false, '40', '[{"x":58.77,"y":53.81},{"x":54.9,"y":53.97},{"x":55.26,"y":58.44},{"x":59.13,"y":58.28}]'::jsonb, '{"x":57.02,"y":56.12}'::jsonb),
    ('17', '62.5x96', 5990, 'North', 'blocked', false, '40', '[{"x":62.79,"y":53.65},{"x":58.77,"y":53.81},{"x":59.13,"y":58.28},{"x":63.15,"y":58.11}]'::jsonb, '{"x":60.96,"y":55.96}'::jsonb),
    ('18', '60x120', 7351, 'North-East', 'blocked', true, '50', '[{"x":70.33,"y":53.33},{"x":62.79,"y":53.65},{"x":63.01,"y":56.43},{"x":70.91,"y":56.11}]'::jsonb, '{"x":66.76,"y":54.89}'::jsonb),
    ('19', '60x125.5', 7623, 'East', 'blocked', false, '50', '[{"x":71.49,"y":58.88},{"x":70.91,"y":56.11},{"x":63.01,"y":56.43},{"x":63.24,"y":59.22}]'::jsonb, '{"x":67.16,"y":57.67}'::jsonb),
    ('20', '60x131', 7895, 'South-East', 'available', true, '50', '[{"x":63.46,"y":62.01},{"x":72.07,"y":61.66},{"x":71.49,"y":58.88},{"x":63.24,"y":59.22}]'::jsonb, '{"x":67.57,"y":60.45}'::jsonb),
    ('21', '71.5x84', 5990, 'South', 'blocked', false, '40', '[{"x":58.88,"y":62.2},{"x":63.46,"y":62.01},{"x":63.15,"y":58.11},{"x":58.56,"y":58.3}]'::jsonb, '{"x":61.01,"y":60.16}'::jsonb),
    ('22', '68.5x84', 5717, 'South', 'available', false, '40', '[{"x":54.46,"y":62.38},{"x":58.88,"y":62.2},{"x":58.56,"y":58.3},{"x":54.15,"y":58.48}]'::jsonb, '{"x":56.51,"y":60.34}'::jsonb),
    ('23', '68.5x85.5', 5717, 'South', 'available', false, '40', '[{"x":49.3,"y":62.6},{"x":54.46,"y":62.38},{"x":54.15,"y":58.48},{"x":50.51,"y":58.63}]'::jsonb, '{"x":52.09,"y":60.64}'::jsonb),
    ('24', '147x89', 13068, 'North', 'blocked', false, '40', '[{"x":58.09,"y":64.1},{"x":48.69,"y":64.49},{"x":47.41,"y":68.45},{"x":57.39,"y":67.88},{"x":58.4,"y":68.01}]'::jsonb, '{"x":53.11,"y":66.27}'::jsonb),
    ('25', '63.5x91.5', 5717, 'North', 'available', false, '40', '[{"x":62.1,"y":63.93},{"x":58.09,"y":64.1},{"x":58.4,"y":68.01},{"x":62.47,"y":68.51}]'::jsonb, '{"x":60.32,"y":66.14}'::jsonb),
    ('26', '55x105', 5717, 'North', 'available', false, '40', '[{"x":65.59,"y":63.79},{"x":62.1,"y":63.93},{"x":62.47,"y":68.51},{"x":66.01,"y":68.95}]'::jsonb, '{"x":64.08,"y":66.3}'::jsonb),
    ('27', '50x117', 5717, 'North', 'available', false, '40', '[{"x":68.75,"y":63.66},{"x":65.59,"y":63.79},{"x":66.01,"y":68.95},{"x":69.2,"y":69.35}]'::jsonb, '{"x":67.41,"y":66.44}'::jsonb),
    ('28', '68.5x83.5', 5717, 'North-East', 'available', true, '40', '[{"x":74.06,"y":63.44},{"x":68.75,"y":63.66},{"x":69.0,"y":66.85},{"x":74.43,"y":66.63}]'::jsonb, '{"x":71.56,"y":65.15}'::jsonb),
    ('29', '75x80', 5990, 'East', 'blocked', false, '30', '[{"x":71.53,"y":70.35},{"x":74.97,"y":70.1},{"x":74.43,"y":66.63},{"x":69.0,"y":66.85},{"x":69.2,"y":69.35},{"x":71.4,"y":69.62}]'::jsonb, '{"x":72.1,"y":68.37}'::jsonb),
    ('30', '69.5x53.5', 3772, 'East', 'blocked', false, '30', '[{"x":72.08,"y":73.56},{"x":75.48,"y":73.33},{"x":74.97,"y":70.1},{"x":71.53,"y":70.35}]'::jsonb, '{"x":73.51,"y":71.83}'::jsonb),
    ('31', '71x52.5', 3792, 'East', 'available', false, '30', '[{"x":72.65,"y":76.85},{"x":75.99,"y":76.61},{"x":75.48,"y":73.33},{"x":72.08,"y":73.56}]'::jsonb, '{"x":74.05,"y":75.08}'::jsonb),
    ('32', '73x52', 3842, 'East', 'available', false, '30', '[{"x":73.23,"y":80.22},{"x":76.52,"y":79.99},{"x":75.99,"y":76.61},{"x":72.65,"y":76.85}]'::jsonb, '{"x":74.6,"y":78.41}'::jsonb),
    ('33', '74.5x51', 3847, 'East', 'available', false, '30', '[{"x":73.81,"y":83.66},{"x":77.04,"y":83.43},{"x":76.52,"y":79.99},{"x":73.23,"y":80.22}]'::jsonb, '{"x":75.15,"y":81.82}'::jsonb),
    ('34', '79.5x49.5', 3965, 'East', 'available', false, '30', '[{"x":74.31,"y":87.34},{"x":77.4,"y":87.12},{"x":77.04,"y":83.43},{"x":73.81,"y":83.66}]'::jsonb, '{"x":75.64,"y":85.37}'::jsonb),
    ('35', '82x47', 3938, 'East', 'available', false, '30', '[{"x":77.4,"y":87.12},{"x":74.31,"y":87.34},{"x":74.84,"y":91.2},{"x":77.76,"y":90.84}]'::jsonb, '{"x":76.06,"y":89.11}'::jsonb);

  insert into public.plots
    (layout_id, plot_number, dimensions, dimension_sqft, facing, status, price_per_sqft, total_price, corner_plot, road_width)
  select v_layout, plot_number, dimensions, dimension_sqft, facing, status, 0, 0, corner_plot, road_width
  from new_plan;

  insert into public.plot_overlays (plot_id, layout_id, coordinates, label_position)
  select p.id, v_layout, n.coordinates, n.label_position
  from new_plan n
  join public.plots p on p.layout_id = v_layout and p.plot_number = n.plot_number;

  update public.site_layouts
  set name = 'Kapila Weekend Villa',
      description = 'Riverside weekend villa plots at Chamalapura, Nanjangud: 35 numbered plots including a clubhouse plot, tree-lined avenues and 30 to 50 ft roads.',
      address = 'Chamalapura, Nanjangud',
      layout_image_url = 'https://vcrdevelopers.in/images/kapila-site-plan.webp'
  where id = v_layout;
end $$;

commit;

-- Result: expect 35 plots (26 available, 9 blocked) and 42 in the old plan.
select l.name, l.is_published, count(*) as plots,
       count(*) filter (where p.status = 'available') as available,
       count(*) filter (where p.status = 'blocked') as blocked
from public.site_layouts l join public.plots p on p.layout_id = l.id
where l.slug in ('kapilla-weekend-villa', 'kapilla-weekend-villa-old-plan')
group by l.id, l.name, l.is_published order by l.is_published desc;
