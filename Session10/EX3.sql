create schema ex3;

create table employees(
  id serial primary key ,
  name varchar,
  position varchar,
  salary decimal(15,2)
);
--1.
create table employees_log(
    employee_id serial primary key ,
    operation varchar,
    old_data jsonb,
    new_data jsonb,
    change_time date default now()
);
--2.
create or replace function fn_employee_log_insert()
returns trigger as $$
    begin
        insert into employees_log(operation, old_data, new_data, change_time)
        VALUES
            ('INSERT',to_json(old),to_json(new),now());
        RETURN new;
    end;
    $$ language plpgsql;

create or replace trigger trg_after_insert
    after insert on employees
    for each row
    execute function fn_employee_log_insert();

insert into employees(name, position, salary)
values ('Le Cam Ly','Manager','20000000');

create or replace function fn_emloyee_log_update()
returns trigger as $$
    begin
        insert into employees_log (operation, old_data, new_data, change_time)
        values ('UPDATE',to_jsonb(old),to_jsonb(new),now());
        RETURN NEW;
    end;
    $$ language plpgsql;

create or replace trigger trg_after_update
    after update on employees
    for each row
    execute function fn_emloyee_log_update();

update employees set name = 'Le Bui Manh Phuc' where id = 5;

create or replace function fn_employee_log_delete()
returns trigger as $$
    begin
        insert into employees_log(operation, old_data, new_data, change_time)
        values ('DELETE',to_jsonb(old),null,now());

        RETURN old;
    end;
    $$ language plpgsql;

create or replace trigger trg_after_delete
    after delete on employees
    for each row
    execute function fn_employee_log_delete();

delete from employees where id = 5;


select *
from employees;

