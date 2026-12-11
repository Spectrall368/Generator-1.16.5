<#--
 # MCreator (https://mcreator.net/)
 # Copyright (C) 2012-2020, Pylo
 # Copyright (C) 2020-2024, Pylo, opensource contributors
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
<#include "mcitems.ftl">
<#include "procedures.java.ftl">
<#include "triggers.java.ftl">
<#assign helmetCustomModel = data.helmetModelName != "Default" && data.getHelmetModel()?? && data.helmetModelPart?has_content>
<#assign bodyCustomModel = data.bodyModelName != "Default" && data.getBodyModel()?? && data.bodyModelPart?has_content && data.armsModelPartL?has_content && data.armsModelPartR?has_content>
<#assign leggingsCustomModel = data.leggingsModelName != "Default" && data.getLeggingsModel()?? && (data.leggingsModelPartL?has_content || data.leggingsModelPartR?has_content)>
<#assign bootsCustomModel = data.bootsModelName != "Default" && data.getBootsModel()?? && data.bootsModelPartL?has_content && data.bootsModelPartR?has_content>
package ${package}.item;

<@javacompress>
public abstract class ${name}Item extends ArmorItem {

	public ${name}Item(EquipmentSlotType type, Item.Properties properties) {
		super(new IArmorMaterial() {
			@Override public int getDurability(EquipmentSlotType type) {
				return new int[]{13, 15, 16, 11}[type.getIndex()] * ${data.maxDamage};
			}

			@Override public int getDamageReductionAmount(EquipmentSlotType type) {
				return new int[] { ${data.damageValueBoots}, ${data.damageValueLeggings}, ${data.damageValueBody}, ${data.damageValueHelmet} }[type.getIndex()];
			}

			@Override public int getEnchantability() {
				return ${data.enchantability};
			}

			@Override public SoundEvent getSoundEvent() {
				<#if data.equipSound?has_content && data.equipSound.getUnmappedValue()?has_content>
				return ForgeRegistries.SOUND_EVENTS.getValue(new ResourceLocation("${data.equipSound}"));
				<#else>
				return null;
				</#if>
			}

			@Override public Ingredient getRepairMaterial() {
				return ${mappedMCItemsToIngredient(data.repairItems)};
			}

			@Override @OnlyIn(Dist.CLIENT) public String getName() {
				return "${registryname}";
			}

			@Override public float getToughness() {
				return ${data.toughness}f;
			}

			@Override public float getKnockbackResistance() {
				return ${data.knockbackResistance}f;
			}
		}, type, properties);
	}

	<#if data.enableHelmet>
	public static class Helmet extends ${name}Item {

		public Helmet() {
			super(EquipmentSlotType.HEAD, new Item.Properties()<@addTab data.creativeTabs/><#if data.helmetImmuneToFire>.isImmuneToFire()</#if><#if data.rarity != "COMMON">.rarity(Rarity.${data.rarity})</#if>);
		}

		<@itemAttributeModifiers data.attributeModifiers?filter(e -> e.armorPieces[0]) "helmet" "EquipmentSlotType.HEAD" data.damageValueHelmet/>

		<#if helmetCustomModel>
		private BipedModel armorModel = null;

		@Override @OnlyIn(Dist.CLIENT) public BipedModel getArmorModel(LivingEntity living, ItemStack stack, EquipmentSlotType slot, BipedModel defaultModel) {
		    if (armorModel == null) {
		        armorModel = new BipedModel(1)
                        <#if data.helmetTranslucency>
                        {
                            @Override
                            public void render(MatrixStack poseStack, IVertexBuilder buffer, int packedLight, int packedOverlay, float r, float g, float b, float alpha) {
                                IVertexBuilder translucentTexture = Minecraft.getInstance().getRenderTypeBuffers().getBufferSource().getBuffer(RenderType.getEntityTranslucent(
                                    new ResourceLocation(
                                    <#if data.helmetModelTexture?has_content && data.helmetModelTexture != "From armor">
                                        ${JavaModName}Items.${REGISTRYNAME}_HELMET.get().getArmorTexture(null, null, null, null)
                                    <#else>
                                        "${modid}:textures/models/armor/${data.armorTextureFile}_layer_1.png"
                                    </#if>)
                                ));
                                super.render(poseStack, translucentTexture, packedLight, packedOverlay, r, g, b, alpha);
                            }
                        }
                        </#if>;
		        armorModel.bipedHead = new ${data.helmetModelName}().${data.helmetModelPart};
		        armorModel.bipedHeadwear = new ${data.helmetModelName}().${data.helmetModelPart};
		        armorModel.isSneak = living.isSneaking();
		        armorModel.isSitting = defaultModel.isSitting;
		        armorModel.isChild = living.isChild();
		    }

		    return armorModel;
		}
		</#if>

		@Override public String getArmorTexture(ItemStack stack, Entity entity, EquipmentSlotType slot, String type) {
			return "${modid}:textures/<#if data.helmetModelTexture?has_content && data.helmetModelTexture != "From armor">entities/${data.helmetModelTexture}<#else>models/armor/${data.armorTextureFile}_layer_1.png</#if>";
		}

		<@addSpecialInformation data.helmetSpecialInformation, "item." + modid + "." + registryname + "_helmet"/>

		<@hasGlow data.helmetGlowCondition/>

		<@piglinNeutral data.helmetPiglinNeutral/>

		<@onArmorTick data.onHelmetTick/>
	}
	</#if>

	<#if data.enableBody>
	public static class Chestplate extends ${name}Item {

		public Chestplate() {
			super(EquipmentSlotType.CHEST, new Item.Properties()<@addTab data.creativeTabs/><#if data.bodyImmuneToFire>.isImmuneToFire()</#if><#if data.rarity != "COMMON">.rarity(Rarity.${data.rarity})</#if>);
		}

		<@itemAttributeModifiers data.attributeModifiers?filter(e -> e.armorPieces[1]) "chestplate" "EquipmentSlotType.CHEST" data.damageValueBody/>

		<#if bodyCustomModel>
		private BipedModel armorModel = null;

		@Override @OnlyIn(Dist.CLIENT) public BipedModel getArmorModel(LivingEntity living, ItemStack stack, EquipmentSlotType slot, BipedModel defaultModel) {
		    if (armorModel == null) {
		        armorModel = new BipedModel(1)
                        <#if data.bodyTranslucency>
                        {
                            @Override
                            public void render(MatrixStack poseStack, IVertexBuilder buffer, int packedLight, int packedOverlay, float r, float g, float b, float alpha) {
                                IVertexBuilder translucentTexture = Minecraft.getInstance().getRenderTypeBuffers().getBufferSource().getBuffer(RenderType.getEntityTranslucent(
                                    new ResourceLocation(
                                    <#if data.bodyModelTexture?has_content && data.bodyModelTexture != "From armor">
                                        ${JavaModName}Items.${REGISTRYNAME}_CHESTPLATE.get().getArmorTexture(null, null, null, null)
                                    <#else>
                                        "${modid}:textures/models/armor/${data.armorTextureFile}_layer_1.png"
                                    </#if>)
                                ));
                                super.render(poseStack, translucentTexture, packedLight, packedOverlay, r, g, b, alpha);
                            }
                        }
                        </#if>;
		        armorModel.bipedBody = new ${data.bodyModelName}().${data.bodyModelPart};

		        <#if data.armsModelPartL?has_content>
		        armorModel.bipedLeftArm = new ${data.bodyModelName}().${data.armsModelPartL};
		        </#if>
		        <#if data.armsModelPartR?has_content>
		        armorModel.bipedRightArm = new ${data.bodyModelName}().${data.armsModelPartR};
		        </#if>

		        armorModel.isSneak = living.isSneaking();
		        armorModel.isSitting = defaultModel.isSitting;
		        armorModel.isChild = living.isChild();
		    }

		    return armorModel;
		}
		</#if>

		@Override public String getArmorTexture(ItemStack stack, Entity entity, EquipmentSlotType slot, String type) {
			return "${modid}:textures/<#if data.bodyModelTexture?has_content && data.bodyModelTexture != "From armor">entities/${data.bodyModelTexture}<#else>models/armor/${data.armorTextureFile}_layer_1.png</#if>";
		}

		<@addSpecialInformation data.bodySpecialInformation, "item." + modid + "." + registryname + "_chestplate"/>

		<@hasGlow data.bodyGlowCondition/>

		<@piglinNeutral data.bodyPiglinNeutral/>

		<@onArmorTick data.onBodyTick/>
	}
	</#if>

	<#if data.enableLeggings>
	public static class Leggings extends ${name}Item {

		public Leggings() {
			super(EquipmentSlotType.LEGS, new Item.Properties()<@addTab data.creativeTabs/><#if data.leggingsImmuneToFire>.isImmuneToFire()</#if><#if data.rarity != "COMMON">.rarity(Rarity.${data.rarity})</#if>);
		}

		<@itemAttributeModifiers data.attributeModifiers?filter(e -> e.armorPieces[2]) "leggings" "EquipmentSlotType.LEGS" data.damageValueLeggings/>

		<#if leggingsCustomModel>
		private BipedModel armorModel = null;

		@Override @OnlyIn(Dist.CLIENT) public BipedModel getArmorModel(LivingEntity living, ItemStack stack, EquipmentSlotType slot, BipedModel defaultModel) {
		    if (armorModel == null) {
		        armorModel = new BipedModel(1)
                        <#if data.leggingsTranslucency>
                        {
                            @Override
                            public void render(MatrixStack poseStack, IVertexBuilder buffer, int packedLight, int packedOverlay, float r, float g, float b, float alpha) {
                                IVertexBuilder translucentTexture = Minecraft.getInstance().getRenderTypeBuffers().getBufferSource().getBuffer(RenderType.getEntityTranslucent(
                                    new ResourceLocation(
                                    <#if data.leggingsModelTexture?has_content && data.leggingsModelTexture != "From armor">
                                        ${JavaModName}Items.${REGISTRYNAME}_LEGGINGS.get().getArmorTexture(null, null, null, null)
                                    <#else>
                                        "${modid}:textures/models/armor/${data.armorTextureFile}_layer_2.png"
                                    </#if>)
                                ));
                                super.render(poseStack, translucentTexture, packedLight, packedOverlay, r, g, b, alpha);
                            }
                        }
                        </#if>;

		        <#if data.leggingsModelPartL?has_content>
		        armorModel.bipedLeftLeg = new ${data.leggingsModelName}().${data.leggingsModelPartL};
		        </#if>
		        <#if data.leggingsModelPartR?has_content>
		        armorModel.bipedRightLeg = new ${data.leggingsModelName}().${data.leggingsModelPartR};
		        </#if>

		        armorModel.isSneak = living.isSneaking();
		        armorModel.isSitting = defaultModel.isSitting;
		        armorModel.isChild = living.isChild();
		    }

		    return armorModel;
		}
		</#if>

		@Override public String getArmorTexture(ItemStack stack, Entity entity, EquipmentSlotType slot, String type) {
			return "${modid}:textures/<#if data.leggingsModelTexture?has_content && data.leggingsModelTexture != "From armor">entities/${data.leggingsModelTexture}<#else>models/armor/${data.armorTextureFile}_layer_2.png</#if>";
		}

		<@addSpecialInformation data.leggingsSpecialInformation, "item." + modid + "." + registryname + "_leggings"/>

		<@hasGlow data.leggingsGlowCondition/>

		<@piglinNeutral data.leggingsPiglinNeutral/>

		<@onArmorTick data.onLeggingsTick/>
	}
	</#if>

	<#if data.enableBoots>
	public static class Boots extends ${name}Item {

		public Boots() {
			super(EquipmentSlotType.FEET, new Item.Properties()<@addTab data.creativeTabs/><#if data.bootsImmuneToFire>.isImmuneToFire()</#if><#if data.rarity != "COMMON">.rarity(Rarity.${data.rarity})</#if>);
		}

		<@itemAttributeModifiers data.attributeModifiers?filter(e -> e.armorPieces[3]) "boots" "EquipmentSlotType.FEET" data.damageValueBoots/>

		<#if bootsCustomModel>
		private BipedModel armorModel = null;

		@Override @OnlyIn(Dist.CLIENT) public BipedModel getArmorModel(LivingEntity living, ItemStack stack, EquipmentSlotType slot, BipedModel defaultModel) {
		    if (armorModel == null) {
		        armorModel = new BipedModel(1)
                        <#if data.bootsTranslucency>
                        {
                            @Override
                            public void render(MatrixStack poseStack, IVertexBuilder buffer, int packedLight, int packedOverlay, float r, float g, float b, float alpha) {
                                IVertexBuilder translucentTexture = Minecraft.getInstance().getRenderTypeBuffers().getBufferSource().getBuffer(RenderType.getEntityTranslucent(
                                    new ResourceLocation(
                                    <#if data.bootsModelTexture?has_content && data.bootsModelTexture != "From armor">
                                        ${JavaModName}Items.${REGISTRYNAME}_BOOTS.get().getArmorTexture(null, null, null, null)
                                    <#else>
                                        "${modid}:textures/models/armor/${data.armorTextureFile}_layer_1.png"
                                    </#if>)
                                ));
                                super.render(poseStack, translucentTexture, packedLight, packedOverlay, r, g, b, alpha);
                            }
                        }
                        </#if>;

		        <#if data.bootsModelPartL?has_content>
		        armorModel.bipedLeftLeg = new ${data.bootsModelName}().${data.bootsModelPartL};
		        </#if>
		        <#if data.bootsModelPartR?has_content>
		        armorModel.bipedRightLeg = new ${data.bootsModelName}().${data.bootsModelPartR};
		        </#if>

		        armorModel.isSneak = living.isSneaking();
		        armorModel.isSitting = defaultModel.isSitting;
		        armorModel.isChild = living.isChild();
		    }

		    return armorModel;
		}
		</#if>

		@Override public String getArmorTexture(ItemStack stack, Entity entity, EquipmentSlotType slot, String type) {
			return "${modid}:textures/<#if data.bootsModelTexture?has_content && data.bootsModelTexture != "From armor">entities/${data.bootsModelTexture}<#else>models/armor/${data.armorTextureFile}_layer_1.png</#if>";
		}

		<@addSpecialInformation data.bootsSpecialInformation, "item." + modid + "." + registryname + "_boots"/>

		<@hasGlow data.bootsGlowCondition/>

		<@piglinNeutral data.bootsPiglinNeutral/>

		<@onArmorTick data.onBootsTick/>
	}
	</#if>
}
</@javacompress>
<#-- @formatter:on -->
<#macro itemAttributeModifiers modifiers armorPart defaultEquipSlot defense>
<#if modifiers?size != 0>
    <#assign hasToughness = data.toughness != 0>
    <#assign hasKnockbackResistance = data.knockbackResistance != 0>

    <#assign slots = [defaultEquipSlot]>
    <#assign hasGlobal = false>
    <#assign defaultModifiers = []>
    <#assign otherModifiers = []>
    <#list modifiers as modifier>
            private static final UUID UUID_${modifier?index} = UUID.fromString("${w.getUUID(registryname + "_" + modifier?index + "." + armorPart)}");

            <#if modifier.equipmentSlot.getUnmappedValue() == "default">
                <#assign eq = defaultEquipSlot>
                <#assign defaultModifiers += [modifier]>
            <#else>
                <#assign eq = modifier.equipmentSlot.getMappedValue(2)>
                <#assign otherModifiers += [modifier]>
            </#if>

            <#if eq?contains("()")>
                <#assign hasGlobal = true>
            <#else>
                <#if !slots?seq_contains(eq)>
                    <#assign slots += [eq]>
                </#if>
            </#if>
    </#list>

    @Override public Multimap<Attribute, AttributeModifier> getAttributeModifiers(EquipmentSlotType equipmentSlot, ItemStack stack) {
    <#if slots?size == 1 && !hasGlobal>
        if (equipmentSlot == ${defaultEquipSlot}) {
            ImmutableMultimap.Builder<Attribute, AttributeModifier> builder = ImmutableMultimap.builder();
            builder.putAll(super.getAttributeModifiers(equipmentSlot, stack));
            builder.put(Attributes.ARMOR, new AttributeModifier(ARMOR_MODIFIER_UUID_PER_SLOT[${defaultEquipSlot}.getIndex()], "Armor modifier", ${defense}, AttributeModifier.Operation.ADDITION));

            <#if hasToughness>
            builder.put(Attributes.ARMOR_TOUGHNESS, new AttributeModifier(ARMOR_MODIFIER_UUID_PER_SLOT[${defaultEquipSlot}.getIndex()], "Armor toughness", ${data.toughness}, AttributeModifier.Operation.ADDITION));
            </#if>
            <#if hasKnockbackResistance>
            builder.put(Attributes.KNOCKBACK_RESISTANCE, new AttributeModifier(ARMOR_MODIFIER_UUID_PER_SLOT[${defaultEquipSlot}.getIndex()], "Armor knockback resistance", ${data.knockbackResistance}, AttributeModifier.Operation.ADDITION));
            </#if>

            <#list modifiers as modifier>
            builder.put(${modifier.attribute}, new AttributeModifier(UUID_${modifier?index}, "Armor modifier", ${modifier.amount}, AttributeModifier.Operation.${getAttributeOperation(modifier.operation)}));
            </#list>

            return builder.build();
        }

        return super.getAttributeModifiers(equipmentSlot, stack);
    }
    <#else>
        <#assign sortedModifiers = defaultModifiers + (otherModifiers?sort_by("equipmentSlot"))>

        <#if hasGlobal>
            ImmutableMultimap.Builder<Attribute, AttributeModifier> builder = ImmutableMultimap.builder();
            builder.putAll(super.getAttributeModifiers(equipmentSlot, stack));
        <#else>
            Multimap<Attribute, AttributeModifier> defaultModifiers = super.getAttributeModifiers(equipmentSlot, stack);
            ImmutableMultimap.Builder<Attribute, AttributeModifier> builder = null;
        </#if>

            if (equipmentSlot == ${defaultEquipSlot}) {
                <#if !hasGlobal>
                builder = initializeBuilder(builder, defaultModifiers);
                </#if>
                builder.put(Attributes.ARMOR, new AttributeModifier(ARMOR_MODIFIER_UUID_PER_SLOT[${defaultEquipSlot}.getIndex()], "Armor modifier", ${defense}, AttributeModifier.Operation.ADDITION));

                <#if hasToughness>
                builder.put(Attributes.ARMOR_TOUGHNESS, new AttributeModifier(ARMOR_MODIFIER_UUID_PER_SLOT[${defaultEquipSlot}.getIndex()], "Armor toughness", ${data.toughness}, AttributeModifier.Operation.ADDITION));
                </#if>
                <#if hasKnockbackResistance>
                builder.put(Attributes.KNOCKBACK_RESISTANCE, new AttributeModifier(ARMOR_MODIFIER_UUID_PER_SLOT[${defaultEquipSlot}.getIndex()], "Armor knockback resistance", ${data.knockbackResistance}, AttributeModifier.Operation.ADDITION));
                </#if>

                <#assign currentSlot = defaultEquipSlot>
                <#assign prevIsGlobal = false>

            <#list sortedModifiers as modifier>
                <#if modifier.equipmentSlot.getUnmappedValue() == "default">
                    <#assign eq = defaultEquipSlot>
                <#else>
                    <#assign eq = modifier.equipmentSlot.getMappedValue(2)>
                </#if>

                <#if currentSlot != eq>
                    <#if !prevIsGlobal>
                    }
                    </#if>

                    <#assign prevIsGlobal = eq?contains("()")>
                    <#assign currentSlot = eq>

                    <#if !prevIsGlobal>
                    if (<#if eq?contains(",")>Arrays.asList(${eq}).contains(equipmentSlot)<#else>equipmentSlot == ${eq}</#if>) {
                    </#if>

                    <#if !hasGlobal>
                    builder = initializeBuilder(builder, defaultModifiers);
                    </#if>

                </#if>
                builder.put(${modifier.attribute}, new AttributeModifier(UUID_${modifiers?seq_index_of(modifier)}, "Armor modifier", ${modifier.amount}, AttributeModifier.Operation.${getAttributeOperation(modifier.operation)}));
            </#list>

            <#if !prevIsGlobal>
            }
            </#if>

            <#if hasGlobal>
            return builder.build();
            <#else>
            return builder != null ? builder.build() : defaultModifiers;
            </#if>
        }

            <#if !hasGlobal>
            private static ImmutableMultimap.Builder<Attribute, AttributeModifier> initializeBuilder(ImmutableMultimap.Builder<Attribute, AttributeModifier> builder,Multimap<Attribute, AttributeModifier> defaults) {
                if (builder == null) {
                    builder = ImmutableMultimap.builder();
                    builder.putAll(defaults);
                }

                return builder;
            }
            </#if>
    </#if>
</#if>
</#macro>