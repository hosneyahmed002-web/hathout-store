// Builds ../supabase/setup.sql = admin email line + schema + starting data from ../store-data.js
const fs = require("fs"), vm = require("vm"), path = require("path");
const ctx = { window: {} }; vm.runInNewContext(fs.readFileSync(path.join(__dirname, "../store-data.js"), "utf8"), ctx);
const HS = ctx.window.HS, J = v => "$j$" + JSON.stringify(v) + "$j$::jsonb", T = v => "$t$" + v + "$t$";
const OWNER = process.argv[2] || "OWNER@EMAIL.COM";
const head = `-- ==\n==\ninsert into public.admins(email) values ('${OWNER}') on conflict do nothing;\n`;
const body = fs.readFileSync(path.join(__dirname, "schema_body.sql"), "utf8");
const rows = HS.products.map(p => `(${T(p.id)},${p.sort||0},${T(p.cat)},${T(p.brand||"")},${T(p.kind||"phone")},${T(p.style||"square")},${p.color?T(p.color):"null"},${T(p.name)},${p.price|0},${p.old|0},${T(p.tag||"")},${!!p.stock},${p.colors?J(p.colors):"null"},${p.storage?J(p.storage):"null"},${p.specs?J(p.specs):"null"},${p.image?T(p.image):"null"})`);
const seed = `
-- ---------- starting data (only added if missing) ----------
insert into public.products (id,sort,cat,brand,kind,style,color,name,price,old,tag,stock,colors,storage,specs,image) values
${rows.join(",\n")}
on conflict (id) do nothing;

insert into public.settings (key, value) values
${Object.entries(HS.settings).map(([k, v]) => `(${T(k)}, ${J(v)})`).join(",\n")}
on conflict (key) do nothing;
`;
// admins table must exist before the email insert: put the email line after the schema
const out = "-- Hathout Store — database setup. Run ONCE in Supabase > SQL Editor.\n" + body + seed + "\n" + head.replace(/^-- =+[\s\S]*?=+\n/, "-- =====================================================================\n--  Shop owner's login email (must match the user in\n--     Authentication > Users). Change it here to add another admin.\n-- =====================================================================\n");
fs.writeFileSync(path.join(__dirname, "../supabase/setup.sql"), out);
console.log("wrote supabase/setup.sql", out.length, "bytes");
