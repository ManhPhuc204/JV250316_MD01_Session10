create schema ex6;

create table Products(
    id serial primary key ,
    name varchar(255),
    stock int
);

create table orders(
    id serial primary key ,
    product_id  int references Products(id),
    quantity int,
    order_status varchar(50)
);

-- Thêm dữ liệu vào bảng Products
INSERT INTO Products (name, stock)
VALUES
    ('Laptop Dell XPS 13', 50),
    ('Apple iPhone 14', 100),
    ('Samsung Galaxy S23', 80),
    ('Headphone Sony WH-1000XM4', 40),
    ('Keyboard Logitech K380', 60);

-- Thêm dữ liệu vào bảng orders
INSERT INTO orders (product_id, quantity, order_status) VALUES
    (1, 2, 'pending'),
    (2, 1, 'completed'),
    (3, 5, 'pending'),
    (4, 3, 'completed'),
    (1, 1, 'completed'),
    (5, 10, 'pending'),
    (2, 2, 'pending'),
    (3, 1, 'completed');

create or replace function trg_product_insert()
returns trigger as
    $$
    declare
        v_stock int;
    begin
        select stock
        into v_stock
        from Products
        where id = NEW.product_id;
        if v_stock < NEW.quantity then
            raise exception 'Khong du so luong ton kho';
        end if;

        update Products set stock = stock - NEW.quantity where id = NEW.product_id;
        return new;
    end;
    $$language plpgsql;

create or replace trigger trg_insert_order
    before insert on orders
    for each row
    execute function trg_product_insert();

INSERT INTO orders (product_id, quantity, order_status) VALUES
    (1, 4, 'pending');


--Khi chỉnh sửa đơn hàng: điều chỉnh tồn kho theo sự thay đổi số lượng

create or replace function fn_trg_before_update()
returns trigger as
    $$
    declare
        v_change_quantity int;
        v_stock int;
    begin
        v_change_quantity := NEW.quantity - OLD.quantity;
        select stock into v_stock from Products where id = NEW.product_id;
        IF v_change_quantity > 0 THEN
        if(v_stock > v_change_quantity) then
            raise exception 'Khong du so luong';
        end if;
        -- dang du so luong
        update Products set stock = stock - v_change_quantity where id = NEW.product_id;

        else
        v_change_quantity := old.quantity - new.quantity ;
        update Products set stock = stock + v_change_quantity where id = NEW.product_id;
        end if;
        RETURN NEW;
    end;
    $$ language plpgsql;

create or replace trigger trg_before_update
    before update on orders
    for each row
    execute function fn_trg_before_update();

update orders set quantity = 5 where id = 1;

create or replace function fn_trg_after_delete()
returns trigger as $$
    begin
        update products
        set stock = stock + old.quantity
        where id = old.product_id;

        RETURN old;
    end;
    $$ language plpgsql;

create or replace trigger trg_after_delete
    after delete on orders
    for each row
    execute function fn_trg_after_delete();

DELETE FROM orders WHERE id = 10;

