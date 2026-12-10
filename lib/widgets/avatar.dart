import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

/// Zdjęcie profilowe albo pierwsza litera nicku.
class Avatar extends StatelessWidget {
  const Avatar({super.key, this.url, this.name, this.radius = 24});

  final String? url;
  final String? name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final letter = (name ?? '').trim().isEmpty ? '?' : name!.trim().characters.first.toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      foregroundImage: url == null ? null : NetworkImage(url!),
      child: Text(
        letter,
        style: TextStyle(fontSize: radius * 0.8, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Wybrane zdjęcie: bajty i typ pliku.
typedef PickedPhoto = ({Uint8List bytes, String mimeType});

/// Wybór zdjęcia z galerii, zmniejszonego do 512 px.
Future<PickedPhoto?> pickPhotoFromGallery() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 512,
    maxHeight: 512,
    imageQuality: 85,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  final name = file.name.toLowerCase();
  final mime =
      file.mimeType ??
      (name.endsWith('.png')
          ? 'image/png'
          : name.endsWith('.webp')
          ? 'image/webp'
          : 'image/jpeg');
  return (bytes: bytes, mimeType: mime);
}

/// Najwięcej, ile przyjmuje schowek zdjęć w Supabase.
const maxPhotoBytes = 2 * 1024 * 1024;
const allowedPhotoTypes = {'image/jpeg', 'image/png', 'image/webp'};

bool isAcceptablePhoto(PickedPhoto p) =>
    p.bytes.lengthInBytes <= maxPhotoBytes && allowedPhotoTypes.contains(p.mimeType);

@visibleForTesting
Future<PickedPhoto?> noPhoto() async => null;
