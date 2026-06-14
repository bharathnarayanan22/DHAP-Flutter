/// Spring's `Page` wrapper:
/// `{ "content": [...], "totalElements": n, "totalPages": n, "number": 0, "size": 20 }`
class PagedResponse<T> {
  final List<T> content;
  final int totalElements;
  final int totalPages;
  final int number;
  final int size;

  const PagedResponse({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.number,
    required this.size,
  });

  bool get isLast => number + 1 >= totalPages;

  factory PagedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) itemFromJson,
  ) {
    return PagedResponse(
      content: (json['content'] as List<dynamic>? ?? [])
          .map((e) => itemFromJson(e as Map<String, dynamic>))
          .toList(),
      totalElements: (json['totalElements'] ?? 0) as int,
      totalPages: (json['totalPages'] ?? 1) as int,
      number: (json['number'] ?? 0) as int,
      size: (json['size'] ?? 20) as int,
    );
  }
}
