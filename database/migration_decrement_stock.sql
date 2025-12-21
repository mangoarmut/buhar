-- Function to decrement stock safely
-- Returns new stock quantity if successful, or raises an error if insufficient stock

create or replace function decrement_stock(
  p_product_id uuid,
  p_quantity int,
  p_variant_id uuid default null
)
returns int
language plpgsql
security definer
as $$
declare
  v_current_stock int;
  v_new_stock int;
begin
  -- If variant_id is provided, update product_variants
  if p_variant_id is not null then
    select stock_quantity into v_current_stock
    from product_variants
    where id = p_variant_id
    for update;

    if v_current_stock is null then
      raise exception 'Variant not found';
    end if;

    if v_current_stock < p_quantity then
      raise exception 'Insufficient stock for variant (Requested: %, Available: %)', p_quantity, v_current_stock;
    end if;

    v_new_stock := v_current_stock - p_quantity;

    update product_variants
    set stock_quantity = v_new_stock,
        updated_at = now()
    where id = p_variant_id;

    -- Also update parent product stock sum could be done here triggers, but for now we focus on the specific item sold.
    -- Optionally update parent stock if you are tracking total there.

  else
    -- Update simple product
    select stock_quantity into v_current_stock
    from products
    where id = p_product_id
    for update;

    if v_current_stock is null then
      raise exception 'Product not found';
    end if;

    if v_current_stock < p_quantity then
      raise exception 'Insufficient stock for product (Requested: %, Available: %)', p_quantity, v_current_stock;
    end if;

    v_new_stock := v_current_stock - p_quantity;

    update products
    set stock_quantity = v_new_stock,
        updated_at = now()
    where id = p_product_id;
  end if;

  return v_new_stock;
end;
$$;
