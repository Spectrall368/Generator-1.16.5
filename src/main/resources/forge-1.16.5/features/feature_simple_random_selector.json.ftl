<#include "mcelements.ftl">
new SingleRandomFeature(ImmutableArrays.asList(<#list input_list$feature as feature>() -> ${toPlacedFeature(input_id_list$feature[feature?index], feature)}<#sep>,</#list>))