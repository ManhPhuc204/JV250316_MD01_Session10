create schema ex4;

create table Products(
    id serial primary key ,
    name varchar(255),
    stock int
);

create table Orders(
  id serial primary key ,
    product_id int references Products(id),
    quantity int
);
INSERT INTO Products(name, stock) VALUES
    ('Giay Nike', 20),
    ('Giay Adidas', 15),
    ('Giay Puma', 10);

INSERT INTO Orders(product_id, quantity) VALUES
    (1, 2),
    (2, 3),
    (3, 1);

--Khi có đơn hàng mới, trừ số lượng tồn kho tương ứng
create or replace function fn_add_product()
returns trigger as $$
    declare
        v_stock int;
    begin
        select stock
        into v_stock
        from products
        where id = NEW.product_id;
        IF v_stock < NEW.quantity THEN
            raise exception 'Không đủ tồn kho';
        end if;
        update Products
        set stock = stock + NEW.quantity
        where id = NEW.product_id;

        RETURN NEW;
    end;
    $$ language plpgsql;

create or replace trigger trg_after_insert_order
    after insert on orders
    for each row
    execute function fn_add_product();

insert into Orders (product_id, quantity) VALUES
                                              ('1','5');
--Khi đơn hàng bị chỉnh sửa, cập nhật tồn kho tương ứng với sự thay đổi số lượng
create or replace function fn_update_product()
returns trigger as $$
    declare
        v_change_quantity int;
        v_stock int;
    begin
        v_change_quantity := NEW.quantity - OLD.quantity;
        select stock into v_stock from Products where id = NEW.product_id;
        IF v_change_quantity > 0 THEN
            IF v_stock < v_change_quantity then
                raise exception 'Khong du so luong';
            end if;
            update Products
            set stock = stock + v_change_quantity
            where id = NEW.product_id;
        else
            update Products
            set stock = stock - v_change_quantity
            where id = NEW.product_id;
        end if;
        return new;
    end;
    $$ language plpgsql;
create or replace trigger trg_before_update
    before update on orders
    for each row
    execute function fn_update_product();


--Khi đơn hàng bị xóa, trả lại số lượng vào tồn kho
create function fn_delete_order()
returns trigger as $$
    begin
        update Products
        set stock = stock + old.quantity
        where id = old.product_id;
        RETURN OLD;
    end;
    $$ language plpgsql;

create or replace trigger trg_after_delete
    after delete on Orders
    for each row
    execute function fn_delete_order();

delete from Orders where id = 1;