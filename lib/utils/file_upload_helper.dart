import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' as file_selector;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class FileUploadHelper {
  FileUploadHelper._();

  static final FileUploadHelper instance = FileUploadHelper._();

  final FirebaseStorage storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();

  Future<String?> pickProfileImage(String uid) async {
    final picked = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) {
      return null;
    }
    final Uint8List data = await picked.readAsBytes();
    final ref = storage.ref().child('tutor_profiles').child('$uid.jpg');
    await ref.putData(
      data,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return ref.getDownloadURL();
  }

  Future<String?> pickVerificationPdf(String uid) async {
    final file = await file_selector.openFile(
      acceptedTypeGroups: [
        file_selector.XTypeGroup(
          label: 'PDF',
          extensions: ['pdf'],
        ),
      ],
    );
    if (file == null) {
      return null;
    }
    final Uint8List data = await file.readAsBytes();
    final ref = storage.ref().child('tutor_documents').child('$uid.pdf');
    await ref.putData(
      data,
      SettableMetadata(contentType: 'application/pdf'),
    );
    return ref.getDownloadURL();
  }
}
