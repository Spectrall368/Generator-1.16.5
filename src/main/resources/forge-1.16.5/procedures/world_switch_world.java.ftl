if (world instanceof ServerWorld) {
	IWorld _switchworld${cbi} = ((ServerWorld) world).getServer().getWorld(${generator.map(field$dimension, "dimensions")});
	if (_switchworld${cbi} != null) {
		worldSwitch${cbi}(_switchworld${cbi} @procedureArgsNoWorld@);
	}
}

<@addAdditionalCode>
private static void worldSwitch${cbi}(IWorld world @procedureSignatureNoWorld@) {
	${statement$worldstatements}
}
</@addAdditionalCode>