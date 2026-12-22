package com.nthn.dumbahh;
import net.minecraft.world.item.ItemStack;
/** Accessors used to repair remote shield animation state. */
public interface ShieldAccess {
    void setActiveItem(ItemStack stack);
    void setItemUseTime(int time);
}
