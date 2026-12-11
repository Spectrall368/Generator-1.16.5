<#--
 # MCreator (https://mcreator.net/)
 # Copyright (C) 2012-2020, Pylo
 # Copyright (C) 2020-2026, Pylo, opensource contributors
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

package ${package}.client;

public class ${JavaModName}SkyboxRenderer {

	<#list dimensions as dimension>
		<#if dimension.enableCustomSkyboxTextures || dimension.enableCustomSunMoonTextures>
			private static final RegistryKey ${dimension.getModElement().getRegistryNameUpper()}
				= RegistryKey.getOrCreateKey(Registry.WORLD_KEY, new ResourceLocation("${modid}:${dimension.getModElement().getRegistryName()}"));
		</#if>
		<#if dimension.enableCustomSkyboxTextures>
			private static final ResourceLocation ${dimension.getModElement().getRegistryNameUpper()}_SKYBOX
				= new ResourceLocation("${modid}:textures/skybox/${dimension.getModElement().getRegistryName()}.png");
		</#if>
		<#if dimension.enableCustomSunMoonTextures>
			private static final ResourceLocation ${dimension.getModElement().getRegistryNameUpper()}_SUN
				= new ResourceLocation("${modid}:textures/${dimension.sunTexture}.png");
			private static final ResourceLocation ${dimension.getModElement().getRegistryNameUpper()}_MOON
				= new ResourceLocation("${modid}:textures/${dimension.moonTexture}.png");
		</#if>
	</#list>

	public static void renderSky(MatrixStack posestack, float partialTick) {
		Minecraft mc = Minecraft.getInstance();
		if (mc.player == null) return;
		TextureManager textureManager = mc.getTextureManager();
		<#list dimensions as dimension>
			<#if dimension.enableCustomSkyboxTextures || dimension.enableCustomSunMoonTextures>
				if (mc.player.world.getDimensionKey() == ${dimension.getModElement().getRegistryNameUpper()}) {
					<#if dimension.enableCustomSkyboxTextures>
						renderCustomSkybox(posestack, textureManager, ${dimension.getModElement().getRegistryNameUpper()}_SKYBOX);
					</#if>
					<#if dimension.enableCustomSunMoonTextures>
						renderCustomSun(posestack, partialTick, mc.player.world, textureManager, ${dimension.getModElement().getRegistryNameUpper()}_SUN);
						renderCustomMoon(posestack, partialTick, mc.player.world, textureManager, ${dimension.getModElement().getRegistryNameUpper()}_MOON);
					</#if>
				}
			</#if>
		</#list>
	}

	public static void renderCustomSun(MatrixStack posestack, float partialTick, World level, TextureManager textureManager, ResourceLocation texture) {
		posestack.push();
		GlStateManager._enableBlend();
		RenderSystem.blendFuncSeparate(GlStateManager.SourceFactor.SRC_ALPHA, GlStateManager.DestFactor.ONE, GlStateManager.SourceFactor.ONE, GlStateManager.DestFactor.ZERO);
		GlStateManager._depthMask(false);
		float f11 = 1.0F - level.getRainStrength(partialTick);
		RenderSystem.color4f(1, 1, 1, f11);
		posestack.rotate(Vector3f.YP.rotationDegrees(-90.0F));
		posestack.rotate(Vector3f.XP.rotationDegrees(level.func_242415_f(partialTick) * 360.0F));
		Matrix4f matrix4f1 = posestack.getLast().getMatrix();
		float f12 = 30.0F;
		textureManager.bindTexture(texture);
		BufferBuilder bufferbuilder = Tesselator.getInstance().getBuilder();
		bufferbuilder.begin(VertexFormat.Mode.QUADS, DefaultVertexFormat.POSITION_TEX);
		bufferbuilder.pos(matrix4f1, -f12, 100.0F, -f12).tex(0.0F, 0.0F).endVertex();
		bufferbuilder.pos(matrix4f1, f12, 100.0F, -f12).tex(1.0F, 0.0F).endVertex();
		bufferbuilder.pos(matrix4f1, f12, 100.0F, f12).tex(1.0F, 1.0F).endVertex();
		bufferbuilder.pos(matrix4f1, -f12, 100.0F, f12).tex(0.0F, 1.0F).endVertex();
		bufferbuilder.finishDrawing();
		WorldVertexBufferUploader.draw(bufferbuilder);
		RenderSystem.color4f(1, 1, 1, 1);
		GlStateManager._disableBlend();
		RenderSystem.defaultBlendFunc();
		GlStateManager._depthMask(true);
		posestack.pop();
	}

	public static void renderCustomMoon(MatrixStack posestack, float partialTick, World level, TextureManager textureManager, ResourceLocation texture) {
		posestack.pushPose();
		GlStateManager._enableBlend();
		RenderSystem.blendFuncSeparate(GlStateManager.SourceFactor.SRC_ALPHA, GlStateManager.DestFactor.ONE, GlStateManager.SourceFactor.ONE, GlStateManager.DestFactor.ZERO);
		GlStateManager._depthMask(false);
		float f11 = 1.0F - level.getRainStrength(partialTick);
		RenderSystem.color4f(1, 1, 1, f11);
		posestack.rotate(Vector3f.YP.rotationDegrees(-90.0F));
		posestack.rotate(Vector3f.XP.rotationDegrees(level.func_242415_f(partialTick) * 360.0F));
		Matrix4f matrix4f1 = posestack.getLast().getMatrix();
		float f12 = 20.0F;
		textureManager.bindTexture(texture);
		int k = level.getMoonPhase();
		int l = k % 4;
		int i1 = k / 4 % 2;
		float f13 = (float)(l) / 4.0F;
		float f14 = (float)(i1) / 2.0F;
		float f15 = (float)(l + 1) / 4.0F;
		float f16 = (float)(i1 + 1) / 2.0F;
		BufferBuilder bufferbuilder = Tesselator.getInstance().getBuilder();
		bufferbuilder.begin(VertexFormat.Mode.QUADS, DefaultVertexFormat.POSITION_TEX);
		bufferbuilder.pos(matrix4f1, -f12, -100.0F, f12).tex(f15, f16).endVertex();
		bufferbuilder.pos(matrix4f1, f12, -100.0F, f12).tex(f13, f16).endVertex();
		bufferbuilder.pos(matrix4f1, f12, -100.0F, -f12).tex(f13, f14).endVertex();
		bufferbuilder.pos(matrix4f1, -f12, -100.0F, -f12).tex(f15, f14).endVertex();
		bufferbuilder.finishDrawing();
		WorldVertexBufferUploader.draw(bufferbuilder);
		RenderSystem.color4f(1, 1, 1, 1);
		GlStateManager._disableBlend();
		RenderSystem.defaultBlendFunc();
		GlStateManager._depthMask(true);
		posestack.popPose();
	}

	public static void renderCustomSkybox(MatrixStack poseStack, TextureManager textureManager, ResourceLocation texture) {
		poseStack.pushPose();
		GlStateManager._enableBlend();
		RenderSystem.defaultBlendFunc();
		GlStateManager._depthMask(false);
		textureManager.bindTexture(texture);
		RenderSystem.color4f(1, 1, 1, 1);
		Tesselator tesselator = Tesselator.getInstance();
		float distance = 100.0F;
		float size = 100.0F;
		renderSkyboxQuad(poseStack, tesselator, -size, distance, -size, 1.0F / 4.0F, 1.0F / 3.0F, size, distance, -size, 2.0F / 4.0F, 1.0F / 3.0F, size, distance, size, 2.0F / 4.0F, 0.0F, -size, distance, size, 1.0F / 4.0F, 0.0F);
		renderSkyboxQuad(poseStack, tesselator, -size, -distance, -size, 1.0F / 4.0F, 2.0F / 3.0F, -size, -distance, size, 1.0F / 4.0F, 3.0F / 3.0F, size, -distance, size, 2.0F / 4.0F, 3.0F / 3.0F, size, -distance, -size, 2.0F / 4.0F, 2.0F / 3.0F);
		renderSkyboxQuad(poseStack, tesselator, -distance, -size, size, 0.0F, 2.0F / 3.0F, -distance, -size, -size, 1.0F / 4.0F, 2.0F / 3.0F, -distance, size, -size, 1.0F / 4.0F, 1.0F / 3.0F, -distance, size, size, 0.0F, 1.0F / 3.0F);
		renderSkyboxQuad(poseStack, tesselator, -size, -size, -distance, 1.0F / 4.0F, 2.0F / 3.0F, size, -size, -distance, 2.0F / 4.0F, 2.0F / 3.0F, size, size, -distance, 2.0F / 4.0F, 1.0F / 3.0F, -size, size, -distance, 1.0F / 4.0F, 1.0F / 3.0F);
		renderSkyboxQuad(poseStack, tesselator, distance, -size, -size, 2.0F / 4.0F, 2.0F / 3.0F, distance, -size, size, 3.0F / 4.0F, 2.0F / 3.0F, distance, size, size, 3.0F / 4.0F, 1.0F / 3.0F, distance, size, -size, 2.0F / 4.0F, 1.0F / 3.0F);
		renderSkyboxQuad(poseStack, tesselator, size, -size, distance, 3.0F / 4.0F, 2.0F / 3.0F, -size, -size, distance, 4.0F / 4.0F, 2.0F / 3.0F, -size, size, distance, 4.0F / 4.0F, 1.0F / 3.0F, size, size, distance, 3.0F / 4.0F, 1.0F / 3.0F);
		RenderSystem.color4f(1, 1, 1, 1);
		GlStateManager._depthMask(true);
		GlStateManager._disableBlend();
		poseStack.popPose();
	}

	private static void renderSkyboxQuad(MatrixStack poseStack, Tesselator tesselator, float x1, float y1, float z1, float u1, float v1, float x2, float y2, float z2, float u2, float v2, float x3, float y3, float z3,
			float u3, float v3, float x4, float y4, float z4, float u4, float v4) {
		Matrix4f matrix = posestack.getLast().getMatrix();
		BufferBuilder buffer = tesselator.getBuilder();
		buffer.begin(VertexFormat.Mode.QUADS, DefaultVertexFormat.POSITION_TEX);
		buffer.vertex(matrix, x1, y1, z1).tex(u1, v1).endVertex();
		buffer.vertex(matrix, x2, y2, z2).tex(u2, v2).endVertex();
		buffer.vertex(matrix, x3, y3, z3).tex(u3, v3).endVertex();
		buffer.vertex(matrix, x4, y4, z4).tex(u4, v4).endVertex();
		buffer.end();
		WorldVertexBufferUploader.draw(buffer);
	}

}

<#-- @formatter:on -->