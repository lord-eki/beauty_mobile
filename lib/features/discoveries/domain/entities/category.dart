class Category {
  final String id;
  final String name;
  final String slug;
  final String? icon;
  final String? parentId;
  final int sortOrder;
  final bool isActive;

  const Category({
    required this.id,
    required this.name,
    required this.slug,
    this.icon,
    this.parentId,
    required this.sortOrder,
    required this.isActive,
  });

  bool get isTopLevel => parentId == null;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Category && other.id == id);

  @override
  int get hashCode => id.hashCode;
}