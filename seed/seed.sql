-- Demo data for `make seed`. Safe to run more than once.
insert into items (name)
select v.name
from (values ('first item'), ('second item'), ('third item')) as v(name)
where not exists (select 1 from items i where i.name = v.name);
