<#--
 # MCreator (https://mcreator.net/)
 # Copyright (C) 2012-2020, Pylo
 # Copyright (C) 2020-2025, Pylo, opensource contributors
 #
 # This program is free software: you can redistribute it and/or modify
 # it under the terms of the GNU General Public License as published by
 # the Free Software Foundation, either version 3 of the License, or
 # (at your option) any later version.
 #
 # This program is distributed in the hope that it will be useful,
 # but WITHOUT ANY WARRANTY; without even the implied warranty of
 # MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 # GNU General Public License for more details.
 #
 # You should have received a copy of the GNU General Public License
 # along with this program.  If not, see <https://www.gnu.org/licenses/>.
 #
 # Additional permission for code generator templates (*.ftl files)
 #
 # As a special exception, you may create a larger work that contains part or
 # all of the MCreator code generator templates (*.ftl files) and distribute
 # that work under terms of your choice, so long as that work isn't itself a
 # template for code generation. Alternatively, if you modify or redistribute
 # the template itself, you may (at your option) remove this special exception,
 # which will cause the template and the resulting code generator output files
 # to be licensed under the GNU General Public License without this special
 # exception.
-->

<#-- @formatter:off -->
<#include "../procedures.java.ftl">
<#include "../mcitems.ftl">
package ${package}.world.features;
<#assign configuration = generator.map(featuretype, "features", 1)>
<#assign placementPattern = r'\$([^$]+)\$'>
<#assign placementMatches = placementcode?matches(placementPattern)>
<#assign placementHardcodedElements = []>
<#list placementMatches as match>
    <#assign placementHardcodedElements = placementHardcodedElements + [match?groups[1]]>
</#list>
<#assign nonHardcodedPlacement = placementcode?replace(placementPattern, "", "r")>
<#assign configurationMatches = configurationcode?matches(placementPattern)>
<#assign configurationHardcodedElements = []>
<#list configurationMatches as match>
    <#assign configurationHardcodedElements = configurationHardcodedElements + [match?groups[1]]>
</#list>
<#assign nonHardcodedConfiguration = configurationcode?replace(placementPattern, "", "r")>
<#assign allHardcodedElements = placementHardcodedElements + configurationHardcodedElements>

<#assign isDimensionTag = false>
<#assign spawnBiomes = w.filterBrokenReferences(data.restrictionBiomes)>
<#if spawnBiomes?has_content>
	<#list spawnBiomes as spawnBiome>
        <#if spawnBiome == "#minecraft:is_overworld" || spawnBiome == "#minecraft:is_nether" || spawnBiome == "#minecraft:is_end">
			<#assign isDimensionTag = true>
			<#assign dimensionTag = spawnBiome>
			<#break>
		</#if>
	</#list>
</#if>

<@javacompress>
public class ${name}Feature extends ${generator.map(featuretype, "features")} {
	private static ${name}Feature FEATURE = null;
	private static ConfiguredFeature<?, ?> CONFIGURED_FEATURE = null;

	public ${name}Feature() {
		super(${generator.map(featuretype, "features", 2)});
	}

	public static Feature<?> feature() {
		FEATURE = new ${name}Feature();
		CONFIGURED_FEATURE = <#if featuretype == "configured_feature_reference">${nonHardcodedConfiguration}<#else>FEATURE.withConfiguration(<#if nonHardcodedConfiguration == "">NoFeatureConfig.field_236559_b_<#else>${nonHardcodedConfiguration}</#if>)</#if><#if data.hasPlacedFeature()>${nonHardcodedPlacement}</#if>;

		Registry.register(WorldGenRegistries.CONFIGURED_FEATURE, new ResourceLocation("${modid}:${registryname}"), CONFIGURED_FEATURE);

		return FEATURE;
	}

	public static ConfiguredFeature<?, ?> configuredFeature() {
	    if (CONFIGURED_FEATURE == null)
	        feature();

		return CONFIGURED_FEATURE;
	}

	public static final Set<ResourceLocation> GENERATE_BIOMES =
	<#if spawnBiomes?has_content && !isDimensionTag>
	ImmutableSet.of(
		<#list spawnBiomes as spawnBiome>
		    <#assign expandedBiomes = expandBiomeTag(spawnBiome)>
		    <#if expandedBiomes?has_content>
                <#list expandedBiomes as expandedBiome>
                new ResourceLocation("${expandedBiome}")<#sep>,
                </#list><#sep>,
		    </#if>
        </#list>
	)
	<#else>
	null
	</#if>;

	<#if spawnBiomes?has_content && isDimensionTag>
	private final Set<RegistryKey<World>> generateDimensions = ImmutableSet.of(
		    <#if dimensionTag == "#minecraft:is_overworld">
		        World.OVERWORLD
		    <#elseif dimensionTag == "#minecraft:is_nether">
		        World.THE_NETHER
		    <#else>
		        World.THE_END
		    </#if>
	);
	</#if>

	<#if featuretype == "feature_simple_block" || (data.hasPlacedFeature() && ((spawnBiomes?has_content && isDimensionTag) || data.hasGenerationConditions() || (allHardcodedElements?size > 0)))>
	@Override public boolean generate(ISeedReader world, ChunkGenerator generator, Random random, BlockPos origin, ${configuration} config) {
		<#-- #4781 - we need to use WorldGenLevel instead of Level, or one can run incompatible procedures in condition -->
		<#if spawnBiomes?has_content && isDimensionTag>
		if (!generateDimensions.contains(world.getWorld().getDimensionKey()))
			return false;
		</#if>

		<#if data.hasPlacedFeature() && (allHardcodedElements?size > 0)>
            <#list allHardcodedElements as element>
            ${element?replace(JavaModName + "Features.RAND", "random")}
            </#list>
		</#if>

		<#if hasProcedure(data.generateCondition)>
		int x = origin.getX();
		int y = origin.getY();
		int z = origin.getZ();
		if (!<@procedureOBJToConditionCode data.generateCondition/>)
			return false;
		</#if>

		<#if featuretype == "feature_simple_block">
			BlockState state = config.state;
			if (state.isValidPosition(world, origin)) {
				if (state.getBlock() instanceof DoublePlantBlock) {
					if (!world.isAirBlock(origin.up()))
						return false;
					((DoublePlantBlock) state.getBlock()).placeAt(world, origin, 2);
				} else
					world.setBlockState(origin, config.state, 2);
				return true;
			}
			return false;
		<#else>
			return super.generate(world, generator, random, origin, config);
		</#if>
	}
	</#if>
}</@javacompress>
<#-- @formatter:on -->
<#function expandBiomeTag biomeTag visitedTags=[]>
    <#local result = []>

    <#if biomeTag?starts_with("#")>
        <#if visitedTags?seq_contains(biomeTag)>
            <#return result>
        </#if>
        <#local nextVisited = visitedTags + [biomeTag]>
        <#local tagFound = false>

        <#local tagElements = w.getWorkspace().getTagElements()>
        <#list tagElements.keySet() as rawKey>
            <#if rawKey.type().name() == "BIOMES">
                <#local currentTag = ("#" + (rawKey.resourcePath()?contains(":")?then("", "minecraft:")) + rawKey.resourcePath())?replace("mod:", modid + ":")>
                <#if currentTag == biomeTag>
                    <#local tagFound = true>
                    <#local biomeEntries = tagElements.get(rawKey)>
                    <#list biomeEntries as entry>
                        <#local entryName = entry.name()>
                        <#if entryName?starts_with("#")>
                            <#local result = result + expandBiomeTag(entryName, nextVisited)>
                        <#else>
                            <#local result = result + [generator.map(entryName, "biomes")]>
                        </#if>
                    </#list>
                    <#break>
                </#if>
            </#if>
        </#list>

        <#if !tagFound>
            <#local result = result + [biomeTag?remove_beginning("#")]>
        </#if>
    <#else>
        <#local result = result + [biomeTag]>
    </#if>

    <#return result>
</#function>