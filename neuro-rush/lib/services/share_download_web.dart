// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';
void downloadScore(Uint8List bytes) {
 final url = html.Url.createObjectUrlFromBlob(html.Blob([bytes], 'image/png'));
 html.AnchorElement(href: url)..download = 'neuro-rush-score.png'..click();
 Future.delayed(const Duration(seconds: 30), () => html.Url.revokeObjectUrl(url));
}
