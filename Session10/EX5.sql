create schema ex5;
create table customers(
    id serial primary key ,
    name varchar not null ,
    email varchar ,
    phone varchar(12),
    address varchar
);

create table customer_log(
  customer_id serial primary key ,
  operation varchar(50),
  old_data jsonb,
  new_data jsonb,
  change_by varchar(100),
  change_time date default now()
);
-- INSERT
create or replace function trg_customer_log_insert()
returns trigger as $$
    begin
        insert into customer_log (operation, old_data, new_data, change_by)
        values ('INSERT',to_jsonb(old),to_jsonb(new),current_user);
        RETURN NEW;
    end;
    $$ language plpgsql;

create or replace trigger trg_insert_log
    after insert on customers
    for each row
    execute function trg_customer_log_insert();

insert into customers (name, email, phone, address)
values
    ('Nguyen Van A','NguyenVanA@gmail.com','0989402268','Nghe An');

-- UPDATE
create or replace function fn_customer_log_update()
returns trigger as $$
    begin
        insert into customer_log (operation, old_data, new_data, change_by)
        VALUES
            ('UPDATE',to_jsonb(old), to_jsonb(new),current_user);

        RETURN NEW;
    end;
    $$ language plpgsql;

create or replace trigger trg_after_update
    after update on customers
    for each row
    execute function fn_customer_log_update();

update customers set email = 'vana@gmail.com' where id = 2

--DELETE
create or replace function fn_customer_log_delete()
RETURNS TRIGGER AS $$
    BEGIN
        insert into customer_log (operation, old_data, new_data, change_by)
        VALUES ('DELETE', to_jsonb(old), to_json(new),current_user);

        RETURN old;
    end;
    $$ language plpgsql;

create or replace trigger trg_after_delete
    after delete on customers
    for each row
    execute function fn_customer_log_delete();

delete
from customers
where id = 2;
