private static int insertInBlockInventory(IWorld world, BlockPos pos, int slotId, int amount, ItemStack itemstack, boolean simulate) {
    AtomicReference<Integer> result = new AtomicReference<>(itemstack.getCount());
    TileEntity entity = world.getTileEntity(pos);
    if (entity != null && slotId >= 0)
		entity.getCapability(CapabilityItemHandler.ITEM_HANDLER_CAPABILITY, null)
		    .ifPresent(capability -> {
		        if (slotId < capability.getSlots()) {
                    ItemStack inserted = itemstack.copy();
                    inserted.setCount(amount);
                    result.set(capability.insertItem(slotId, inserted, simulate).getCount());
                }
            });

	return result.get();
}