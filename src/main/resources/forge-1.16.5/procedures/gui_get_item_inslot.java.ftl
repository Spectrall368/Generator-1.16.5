<#if w.hasElementsOfType("gui")>
/*@ItemStack*/(${input$entity} instanceof PlayerEntity && ((PlayerEntity) ${input$entity}).openContainer instanceof ${JavaModName}Menus.MenuAccessor ?
	((${JavaModName}Menus.MenuAccessor) ((PlayerEntity) ${input$entity}).openContainer).getSlots().get(${opt.toInt(input$slotid)}).getStack() : ItemStack.EMPTY)
<#else>
/*@ItemStack*/ItemStack.EMPTY
</#if>