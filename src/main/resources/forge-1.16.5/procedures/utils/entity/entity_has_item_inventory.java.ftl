private static boolean hasEntityInInventory(Entity entity, ItemStack itemstack) {
	if (entity instanceof PlayerEntity) {
	    PlayerInventory inventory = ((PlayerEntity) entity).inventory;
	    List<NonNullList<ItemStack>> compartments = com.google.common.collect.ImmutableArrays.asList(inventory.mainInventory, inventory.armorInventory, inventory.offHandInventory);
        for (List<ItemStack> list : compartments) {
            for (ItemStack itemstack2 : list) {
                if (itemstack.isItemEqual(itemstack2)) {
                    return true;
                }
            }
        }
    }
	return false;
}