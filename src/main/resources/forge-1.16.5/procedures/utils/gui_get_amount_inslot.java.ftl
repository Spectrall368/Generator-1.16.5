private static int getAmountInGUISlot(Entity entity, int sltid) {
	<#if w.hasElementsOfType("gui")>
	if(entity instanceof PlayerEntity && ((PlayerEntity) entity).openContainer instanceof ${JavaModName}Menus.MenuAccessor) {
		ItemStack stack = ((${JavaModName}Menus.MenuAccessor) ((PlayerEntity) entity).openContainer).getSlots().get(sltid).getStack();
		if(stack != null)
			return stack.getCount();
	}
	</#if>
	return 0;
}