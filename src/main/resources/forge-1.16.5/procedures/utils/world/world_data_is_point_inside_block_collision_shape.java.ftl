private static boolean isPointInsideBlockCollisionShape(IWorld world, Vector3d point) {
    BlockPos pos = new BlockPos(point);
    VoxelShape shape = world.getBlockState(pos).getCollisionShape(world, pos);
    if (shape.isEmpty())
        return false;
    Vector3d local = point.subtract(pos.getX(), pos.getY(), pos.getZ());
    return shape.toBoundingBoxList().stream().anyMatch(box -> box.contains(local));
}