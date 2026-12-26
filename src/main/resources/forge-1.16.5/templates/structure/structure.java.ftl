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
package ${package}.world.structures;

public class ${name}Structure extends ${JavaModName}StructureBase {
    private static final StructureConfiguration INSTANCE = new StructureConfiguration(${[data.size, 7]?min}, StructureConfiguration.<#if data.useStartHeight>${data.startHeightProviderType?replace("UNIFORM", "UniformHeight")?replace("VERY_BIASED_TO_BOTTOM", "VeryBiasedToBottomHeight")?replace("BIASED_TO_BOTTOM", "BiasedToBottomHeight")?replace("TRAPEZOID", "TrapezoidHeight")}.of(${data.startHeightMin}, ${data.startHeightMax})<#else>ConstantHeight.of(0)</#if>, Optional.<#if !data.useStartHeight>of(Heightmap.Type.${data.surfaceDetectionType}<#else>empty(</#if>), ${data.maxDistanceFromCenter});

    public ${name}Structure() {
        super("${registryname}");
    }

    @Override public GenerationStage.Decoration getDecorationStage() {
        return GenerationStage.Decoration.${data.generationStep};
    }

    <#if spawnBiomes?has_content && !isDimensionTag>
    @Override public Set<ResourceLocation> getBiomes() {
        return ImmutableSet.of(
		<#list spawnBiomes as spawnBiome>
		    <#assign expandedBiomes = expandBiomeTag(spawnBiome)>
		    <#if expandedBiomes?has_content>
                <#list expandedBiomes as expandedBiome>
                new ResourceLocation("${expandedBiome}")<#sep>,
                </#list><#sep>,
		    </#if>
        </#list>
        );
    }
	</#if>

	<#if spawnBiomes?has_content && isDimensionTag>
    @Override public Set<RegistryKey<World>> getDimensions() {
        return ImmutableSet.of(
		    <#if dimensionTag == "#minecraft:is_overworld">
		        World.OVERWORLD
		    <#elseif dimensionTag == "#minecraft:is_nether">
		        World.THE_NETHER
		    <#else>
		        World.THE_END
		    </#if>
        );
	}
	</#if>

    @Override public StructureSeparationSettings getStructureFeatureConfiguration() {
        return new StructureSeparationSettings(${data.spacing}, ${data.separation}, ${thelper.randompositiveint(registryname)});
    }

    <#if data.terrainAdaptation != "none">
    @Override public boolean isSurroundedByLand() {
        return true;
    }
	</#if>

    @Override public StructureFeature<?, ?> configuredFeature() {
        return ${JavaModName}Structures.${REGISTRYNAME}.get().withConfiguration(INSTANCE);
    }
}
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