# NovaTech Store

متجر إلكترونيات تجريبي مبني لكتاب «طريقك إلى Agentic AI»:
واجهة متجر (index.html) + لوحة تحكم أدمن (admin.html)، الاثنان متصلان
بنفس قاعدة بيانات Supabase (PostgreSQL).

- `config.js` لا يُرفع على GitHub — يتولد وقت النشر من Environment Variables.
- `schema.sql` يبني الجداول والبيانات التجريبية ودالة `place_order`.
