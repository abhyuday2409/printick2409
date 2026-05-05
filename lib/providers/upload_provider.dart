import 'dart:io';
import 'package:flutter/material.dart';
import 'package:printick/services/supabase_storage_service.dart';
class UploadProvider extends ChangeNotifier {
  /// FILE
  File? file;
  String? fileName;
  String? uploadedFilePath;
  String? fileUrl;

  /// PRINT SETTINGS
  int copies = 1;
  bool isColor = false;

  int? pages; // 👈 IMPORTANT (nullable)

  /// PRICE
  double price = 0;
  bool isUploading = false;
  bool isUploaded = false;
  double uploadProgress = 0; // 0 → 100
  String? uploadError;

  void setError(String error) {
  uploadError = error;
  notifyListeners();
}

void clearError() {
  uploadError = null;
}

  /// SET FILE
  void setFile(File pickedFile) {
    uploadProgress = 0;
    file = pickedFile;
    fileName = pickedFile.path.split('/').last;
    pages = null; // 👈 show Detecting
    price = 0;
    isUploaded = false;
    // calculatePrice();
    notifyListeners();
  }

  void setPages(int value) {
    pages = value;
    calculatePrice();
    notifyListeners();
  }

void setProgress(double value) {
  uploadProgress = value;
  notifyListeners();
}
  /// REMOVE FILE
 Future<void> removeFile() async {
    if (uploadedFilePath != null) {
    await SupabaseStorageService.deletePdf(uploadedFilePath!);
  }

      file = null;
      fileName = null;
      pages = null;     // 👈 reset pages
      price = 0;        // 👈 reset price
      copies = 1;       // 👈 reset copies
      isColor = false;  // 👈 reset to B/W
      fileUrl = null;
      uploadedFilePath = null;
      isUploaded = false;
      notifyListeners();

  }

  void resetStateOnly() {
  file = null;
  fileName = null;
  pages = null;
  price = 0;
  copies = 1;
  isColor = false;
  fileUrl = null;
  uploadedFilePath = null;
  isUploaded = false;
  uploadProgress = 0;
  uploadError = null;

  notifyListeners();
}

  /// COPIES
  void increaseCopies() {
    copies++;
    calculatePrice();
    notifyListeners();
  }

  void decreaseCopies() {
    if (copies > 1) {
      copies--;
      calculatePrice();
      notifyListeners();
    }
  }

  /// COLOR
  void toggleColor(bool value) {
    isColor = value;
    calculatePrice();
    notifyListeners();
  }
  /// PRICE LOGIC
void calculatePrice() {
  if (pages == null) return;

  // ✅ ONLY price per page
  price = isColor ? 5.0 : 1.0;

  notifyListeners();
}

  void setUploading(bool value) {
    isUploading = value;
    
    notifyListeners();
  }

void setUploadResult(String url, String path) {
  fileUrl = url;
  uploadedFilePath = path;
  isUploaded = true;
  uploadProgress = 100;
  notifyListeners();
}
}
