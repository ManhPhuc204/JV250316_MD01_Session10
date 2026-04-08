create schema ex2;

create table customers(
    id serial primary key ,
    name varchar,
    credit_limit numeric
);
create table orders(
  id serial primary key ,
  customer_id int references customers(id),
  order_amount int
);

INSERT INTO customers(name, credit_limit) VALUES
                                              ('Nguyen Van A', 10000000),
                                              ('Tran Thi B', 5000000),
                                              ('Le Van C', 8000000);
INSERT INTO orders(customer_id, order_amount) VALUES
                                                  (1, 2000000),
                                                  (1, 3000000),
                                                  (2, 1000000),
                                                  (3, 2500000);
--1.
create or replace function fn_check_credit_limit()
returns trigger as $$
    declare
        v_credit numeric;
        v_total numeric;
    begin
        select credit_limit into v_credit from customers where id = NEW.customer_id;
        select sum(order_amount) into v_total from orders where customer_id = NEW.customer_id;
        if v_credit < (v_total + NEW.order_amount) then
            raise exception 'Khong du han muc';
        end if;
      RETURN NEW;
    end;
    $$ language plpgsql;

create or replace trigger trg_after_insert_order
    after insert on orders
    for each row
    execute function fn_check_credit_limit();

insert into orders(customer_id, order_amount) VALUES
                                                  ('1','20000000');