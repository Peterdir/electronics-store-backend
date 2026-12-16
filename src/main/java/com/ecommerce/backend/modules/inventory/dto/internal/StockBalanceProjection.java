package com.ecommerce.backend.modules.inventory.dto.internal;

import com.ecommerce.backend.modules.inventory.entity.Inventory;

public interface StockBalanceProjection {
    Inventory getInventory();

    Long getRemaining();
}
