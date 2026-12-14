/// Global text-size preference for the application.
enum AppTextSize {
  small(0.9),
  medium(1.0),
  large(1.2);

  const AppTextSize(this.scaleFactor);

  final double scaleFactor;

  String toJson() => name;

  static AppTextSize fromJson(String value) => AppTextSize.values.firstWhere(
    (size) => size.name == value,
    orElse: () => AppTextSize.medium,
  );
}
