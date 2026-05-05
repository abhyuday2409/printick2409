import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:printick/providers/upload_provider.dart';
import 'package:printick/services/file_service.dart';
import 'package:pdfx/pdfx.dart';
import 'package:printick/services/pdf_service.dart';
import 'package:printick/services/supabase_storage_service.dart';
// import 'package:printick/services/order_supa_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:printick/core/utils/app_message.dart';
import 'package:printick/screens/user/checkout/checkout_screen.dart';

class UploadScreen extends StatelessWidget {
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 177, 186, 246),
              Color.fromARGB(255, 234, 191, 233),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// 🔹 Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),

                  child: Column(
                    children: [
                      const _HeaderSection(),
                      const SizedBox(height: 10),

                      /// Upload card
                      Consumer<UploadProvider>(
                        builder: (context, provider, _) {
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: provider.file == null
                                ? const _UploadCard()
                                : const SizedBox(),
                          );
                        },
                      ),

                      const SizedBox(height: 10),

                      /// Preview
                      Consumer<UploadProvider>(
                        builder: (context, provider, _) {
                          if (provider.file == null) return const SizedBox();

                          return FilePreviewCard(
                            file: provider.file!,
                            fileName: provider.fileName!,
                            onRemove: provider.removeFile,
                          );
                        },
                      ),

                      const SizedBox(height: 10),

                      const PrintOptions(),

                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),

              /// Bottom button
              const _BottomUploadButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  const _HeaderSection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Upload 📄",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 5),
              Text(
                "Upload your documents",
                style: TextStyle(color: Colors.black54),
              ),
            ],
          ),
          Row(
            children: [
              _iconButton(Icons.history),
              const SizedBox(width: 10),
              _iconButton(Icons.more_vert),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon) {
    return Container(
      height: 45,
      width: 45,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      // padding: const EdgeInsets.only(bottom: 20),
      child: Icon(icon),
    );
  }
}

class _UploadCard extends StatelessWidget {
  const _UploadCard();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 110, // 🔥 reduced height
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF8E7CFF)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              height: 55,
              width: 55,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.cloud_upload, color: Colors.white),
            ),

            const SizedBox(width: 15),

            // Text
            const Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Choose File",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Only PDF Supported",
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),

            // Button
            ElevatedButton(
              onPressed: () async {
                final provider = context.read<UploadProvider>();

                final file = await FileService.pickPdf();

                if (file != null) {
                  provider.setFile(file); // 👈 shows Detecting...
                  final pages = await PdfService.getPageCount(file);
                  provider.setPages(pages); // 👈 updates instantly
                }
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text("Choose"),
            ),
          ],
        ),
      ),
    );
  }
}

class FilePreviewCard extends StatefulWidget {
  final File file;
  final String fileName;
  final VoidCallback onRemove;

  const FilePreviewCard({
    super.key,
    required this.file,
    required this.fileName,
    required this.onRemove,
  });

  @override
  State<FilePreviewCard> createState() => _FilePreviewCardState();
}

class _FilePreviewCardState extends State<FilePreviewCard> {
  late PdfControllerPinch controller;

  @override
  void initState() {
    super.initState();

    controller = PdfControllerPinch(
      document: PdfDocument.openFile(widget.file.path),
    );
  }

  @override
  void dispose() {
    controller.dispose(); // 👈 IMPORTANT
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Container(
        height: 250,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 255, 255, 255).withOpacity(0.85),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: PdfViewPinch(
                  controller: controller, // ✅ FIXED
                ),
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.fileName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleSwitch extends StatefulWidget {
  const _ToggleSwitch();

  @override
  State<_ToggleSwitch> createState() => _ToggleSwitchState();
}

class _ToggleSwitchState extends State<_ToggleSwitch> {
  bool isColor = false;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: isColor,
      onChanged: (value) {
        setState(() {
          isColor = value;
        });
      },
    );
  }
}
// class PrintOptions extends StatefulWidget {
//   const PrintOptions({super.key});

//   @override
//   State<PrintOptions> createState() => _PrintOptionsState();
// }

class PrintOptions extends StatelessWidget {
  const PrintOptions({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<UploadProvider>(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(226, 255, 255, 255),
              Color.fromARGB(255, 232, 162, 226),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          color: Colors.white.withOpacity(0.7),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            /// COPIES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Copies",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                Row(
                  children: [
                    _btn(Icons.remove, provider.decreaseCopies),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text("${provider.copies}"),
                    ),

                    _btn(Icons.add, provider.increaseCopies),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            /// PRINT TYPE
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Print Type",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                Row(
                  children: [
                    _chip("B/W", !provider.isColor, () {
                      provider.toggleColor(false);
                    }),
                    const SizedBox(width: 8),
                    _chip("Color", provider.isColor, () {
                      provider.toggleColor(true);
                    }),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            /// PAGES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Pages",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                Text(
                  provider.pages == null
                      ? "Detecting..."
                      : "${provider.pages} pages",
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Estimated Cost:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                
                Text(
                  provider.price == 0 ? "Calculating..." :"₹${(provider.pages! * provider.copies * provider.price).toStringAsFixed(2)}",
                  style: const TextStyle(
                    // fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 🔘 BUTTON (+ / -)
  Widget _btn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 32,
        width: 32,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
    );
  }

  /// 🔘 CHIP (B/W & Color)
  Widget _chip(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.black),
        ),
        child: Text(
          text,
          style: TextStyle(color: active ? Colors.white : Colors.black),
        ),
      ),
    );
  }
}

class _BottomUploadButton extends StatefulWidget {
  const _BottomUploadButton();

  @override
  State<_BottomUploadButton> createState() => _BottomUploadButtonState();
}

class _BottomUploadButtonState extends State<_BottomUploadButton> {
  bool isPressed = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onTapDown: (_) {
            setState(() => isPressed = true);
          },
          onTapUp: (_) {
            setState(() => isPressed = false);
          },
          onTapCancel: () {
            setState(() => isPressed = false);
          },

          /// 🔥 ONLY THIS WRAPPER ADDED
          child: AnimatedContainer(
            alignment: Alignment.center,
            duration: const Duration(milliseconds: 100),
            transform: Matrix4.identity()..scale(isPressed ? 0.90 : 1.0),

            child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap:
                  (context.watch<UploadProvider>().isUploading)
                      // (context.watch<UploadProvider>().isUploaded)
                  ? null
                  : () async {
                      HapticFeedback.vibrate();
                      setState(() => isPressed = true);

                      Future.delayed(const Duration(milliseconds: 100), () {
                      if (mounted) setState(() => isPressed = false);
                      });

                      final provider = context.read<UploadProvider>();
                      if (provider.isUploaded) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CheckoutScreen(
                fileName: provider.fileName ?? "file.pdf",
                fileUrl: provider.fileUrl ?? "",
                pages: provider.pages!,
                copies: provider.copies,
                isColor: provider.isColor,
                price: provider.price,
              ),
            ),
          );
          return;
        }
                      if (provider.uploadError != null) {
                        provider.clearError();
                        provider.setProgress(0);
                      }

                      if (provider.file == null) {
                    AppMessage.show(
  context,
  "Please select a file before uploading",
  type: MessageType.warning,
);
                        return;
                      }

                      if (provider.pages == null) {
AppMessage.show(
  context,
  "Please wait! Detecting total pages...",
  type: MessageType.warning,
);
                        return;
                      }

                    if (provider.pages == 0) {
  provider.removeFile();
  AppMessage.show(
    context,
    "Invalid PDF file selected",
    type: MessageType.error,
  );
  return;
}

                      provider.setUploading(true);
                      provider.setProgress(0);

                      /// 🔥 SIMULATED PROGRESS LOOP
                      Future.doWhile(() async {
                        await Future.delayed(const Duration(milliseconds: 120));

                        if (!provider.isUploading) return false;

                        if (provider.uploadProgress < 90) {
                          provider.setProgress(provider.uploadProgress + 4);
                          return true;
                        }

                        return false;
                      });
                      provider.clearError();
                      try {
                        final firebaseUser = FirebaseAuth.instance.currentUser;

                        /// 🔴 CHECK LOGIN
                        if (firebaseUser == null) {
                          AppMessage.show(
  context,
  "Please Login first before uploading",
  type: MessageType.warning,
);
                          return;
                        }

                        /// 🔹 EXTRACT USER DATA (USE SAME OBJECT EVERYWHERE)
                        final userId = firebaseUser.uid;
                        // final userName = firebaseUser.displayName ?? "User";
                        // final userEmail = firebaseUser.email ?? "";

                        /// 🔹 UPLOAD FILE
                        final result = await SupabaseStorageService.uploadPdf(
                          provider.file!,
                          userId,
                        );

                        if (result == null) throw Exception();

                        provider.setUploadResult(
                          result['url']!,
                          result['path']!,
                        );

                        /// 🔹 SAVE ORDER (NO DUPLICATE USER CALL)
                        // await OrderService.createOrder(
                        //   userId: userId,
                        //   userName: userName,
                        //   userEmail: userEmail,

                        //   fileUrl: result['url']!,
                        //   fileName: provider.fileName ?? "file.pdf",
                        //   pageCount: provider.pages ?? 0,

                        //   copies: provider.copies,
                        //   isColor: provider.isColor,
                        //   price: provider.price,
                        // );

                        AppMessage.show(
                      context,
                       "Upload Success",
                          type: MessageType.success,
                        );
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => CheckoutScreen(
      fileName: provider.fileName ?? "file.pdf",
      fileUrl: result['url']!,
      pages: provider.pages!,
      copies: provider.copies,
      isColor: provider.isColor,
      price: provider.price,
    ),
  ),
);

                      } catch (e) {
                        print("ERROR 👉 $e");
                        provider.setError("Upload failed. Tap to retry.");
                        AppMessage.show(
  context,
  "Upload Failed",
  type: MessageType.error,
);
                      } finally {
                        provider.setUploading(false);
                      }

          // TODO: Navigate to Checkout Screen            
      },
              child: Container(
                height: 55,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color.fromARGB(255, 186, 175, 239),
                      Color.fromARGB(255, 181, 97, 179),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15),

                  /// SAME SHADOW (kept, just slightly adjusted for visibility)
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 12,
                      offset: const Offset(10, 20), // 👈 visible movement
                    ),
                  ],
                ),
                child: Consumer<UploadProvider>(
                  builder: (context, provider, _) {
                    /// 🔥 UPLOADING STATE
                    if (provider.isUploading) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Uploading ${provider.uploadProgress.toInt()}%",
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 6),

                          /// 🔥 MODERN PROGRESS BAR
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: provider.uploadProgress / 100,
                              minHeight: 5,
                              backgroundColor: Colors.white24,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                    if (provider.uploadError != null) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.refresh,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Retry Upload",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      );
                    }

                    /// 🔥 AFTER UPLOAD
                    if (provider.isUploaded) {
                      return const Text(
                        "Continue 🖨️...",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      );
                    }

                    /// 🔥 DEFAULT
                    return const Text(
                      "Upload Now",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 237, 223, 241),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
