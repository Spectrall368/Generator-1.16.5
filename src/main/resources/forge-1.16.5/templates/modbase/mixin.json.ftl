<#assign mixins = []>
<#assign clientMixins = []>
<#if w.getGElementsOfType("block")?filter(e -> e.isSign())?size != 0>
	<#assign mixins = mixins + ['BlockEntityTypeAccessor']>
</#if>
<#if w.getGElementsOfType('enchantment')?filter(e -> e.effectsxml?contains('ench_component_prevent_armor_change') || e.effectsxml?contains('ench_component_prevent_equipment_drop'))?size != 0>
	<#assign mixins = mixins + ['EnchantmentHelperMixin']>
</#if>
<#if w.getGElementsOfType('dimension')?filter(e -> e.enableCustomSkyboxTextures || e.enableCustomSunMoonTextures)?size != 0>
    <#assign clientMixins = clientMixins + ['LevelRendererMixin']>
</#if>
{
  "required": true,
  "package": "${package}.mixin",
  "compatibilityLevel": "JAVA_8",
  "refmap": "${modid}.refmap.json",
  "mixins": [
	<#list mixins as mixin>"${mixin}"<#sep>,</#list>
  ],
  "client": [
    <#list clientMixins as mixin>"${mixin}"<#sep>,</#list>
  ],
  "injectors": {
    "defaultRequire": 1
  },
  "minVersion": "0.8.4"
}