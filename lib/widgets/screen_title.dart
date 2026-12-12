import 'package:flutter/material.dart';

// Ekranların üstündeki büyük başlık. İsteğe bağlı olarak başlığın üstünde
// (ör. "Günaydın") ve altında (ör. açıklama) küçük birer satır olabilir.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key, this.overline, this.subtitle});

  final String title;
  final String? overline;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final small = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.normal,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (overline != null) Text(overline!, style: small),
        Text(title),
        if (subtitle != null) Text(subtitle!, style: small),
      ],
    );
  }
}
