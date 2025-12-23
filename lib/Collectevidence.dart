import 'dart:io';
import 'package:evidenceprotection/login.dart';
import 'package:evidenceprotection/register.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class CollectEvidencePage extends StatefulWidget {
  int cid;
  CollectEvidencePage({super.key, required this.cid});

  @override
  State<CollectEvidencePage> createState() => _CollectEvidencePageState();
}

class _CollectEvidencePageState extends State<CollectEvidencePage> {
  final _formKey = GlobalKey<FormState>();
  final Dio _dio = Dio();
  final ImagePicker _picker = ImagePicker();

  String? _selectedCrimeType;
  String? _selectedStatus;

  final TextEditingController evidenceTextCtrl = TextEditingController();
  final TextEditingController accusedCtrl = TextEditingController();
  final TextEditingController victimCtrl = TextEditingController();

  File? _evidenceImage;
  File? _evidenceVideo;

  bool _loading = false;

  final List<String> crimeTypes = [
    "Theft",
    "Assault",
    "Fraud",
    "Homicide",
    "Cyber Crime",
  ];

  final List<String> statusOptions = ["Pending", "Submitted", "Reviewed"];

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _evidenceImage = File(picked.path);
      });
    }
  }

  Future<void> _pickVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _evidenceVideo = File(result.files.single.path!);
      });
    }
  }

  Future<void> _submitEvidence() async {
    if (!_formKey.currentState!.validate()) return;
    if (_evidenceImage == null || _evidenceVideo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select both image and video")),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final formData = FormData.fromMap({
        "evidence": evidenceTextCtrl.text.trim(),
        'id': widget.cid,
        "aquest": accusedCtrl.text.trim(),
        "victim": victimCtrl.text.trim(),
        "status": _selectedStatus,
        "Img": await MultipartFile.fromFile(
          _evidenceImage!.path,
          filename: "evidence_image.jpg",
        ),
        "video": await MultipartFile.fromFile(
          _evidenceVideo!.path,
          filename: "evidence_video.mp4",
        ),
      });

      final response = await _dio.post(
        "$baseurl/evidence/$loginid",
        data: formData,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Evidence submitted successfully ✅")),
        );

        // Clear form
        setState(() {
          _evidenceImage = null;
          _evidenceVideo = null;
          _selectedCrimeType = null;
          _selectedStatus = null;
        });
        _formKey.currentState!.reset();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to submit evidence")),
        );
      }
    } on DioException catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message ?? "Network error")));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    evidenceTextCtrl.dispose();
    accusedCtrl.dispose();
    victimCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text(
          "Collect Evidence",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF1E1E1E),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF2D2D2D), width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade800.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.add_circle_outline,
                        color: Colors.blue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "New Evidence Collection",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Form
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Evidence Description
                    _buildLabel("Evidence Description"),
                    _buildTextField(
                      controller: evidenceTextCtrl,
                      hint: "Describe the evidence",
                      maxLines: 3,
                      icon: Icons.description_outlined,
                      validator: (v) =>
                          v!.isEmpty ? "Enter evidence description" : null,
                    ),
                    const SizedBox(height: 20),

                    // Accused
                    _buildLabel("Accused"),
                    _buildTextField(
                      controller: accusedCtrl,
                      hint: "Enter accused name",
                      icon: Icons.person_off_outlined,
                      validator: (v) =>
                          v!.isEmpty ? "Enter accused name" : null,
                    ),
                    const SizedBox(height: 20),

                    // Victim
                    _buildLabel("Victim"),
                    _buildTextField(
                      controller: victimCtrl,
                      hint: "Enter victim name",
                      icon: Icons.person_outline,
                      validator: (v) => v!.isEmpty ? "Enter victim name" : null,
                    ),
                    const SizedBox(height: 20),

                    // Status
                    _buildLabel("Status"),
                    _buildDropdown(
                      value: _selectedStatus,
                      items: statusOptions,
                      hint: "Select status",
                      icon: Icons.circle_outlined,
                      validator: (v) => v == null ? "Select status" : null,
                      onChanged: (val) {
                        setState(() {
                          _selectedStatus = val;
                        });
                      },
                    ),
                    const SizedBox(height: 20),

                    // Media Section Header
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        children: [
                          Container(
                            height: 16,
                            width: 3,
                            decoration: BoxDecoration(
                              color: const Color(0xFFBB86FC),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "Evidence Media",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Image Upload
                    _buildMediaButton(
                      icon: Icons.image_outlined,
                      title: "Evidence Image",
                      subtitle: _evidenceImage == null
                          ? "Upload JPG/PNG file"
                          : "Image selected",
                      file: _evidenceImage,
                      onPressed: _pickImage,
                      iconColor: Colors.green,
                    ),
                    const SizedBox(height: 16),

                    // Video Upload
                    _buildMediaButton(
                      icon: Icons.videocam_outlined,
                      title: "Evidence Video",
                      subtitle: _evidenceVideo == null
                          ? "Upload MP4/Video file"
                          : "Video selected",
                      file: _evidenceVideo,
                      onPressed: _pickVideo,
                      iconColor: Colors.blue,
                    ),
                    const SizedBox(height: 32),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submitEvidence,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFBB86FC),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.black,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.cloud_upload_outlined, size: 22),
                                  SizedBox(width: 10),
                                  Text(
                                    "Submit Evidence",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey.shade300,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2D2D2D), width: 1),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade500),
          prefixIcon: Icon(icon, color: Colors.grey.shade400),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 16,
          ),
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required String hint,
    required IconData icon,
    required String? Function(String?)? validator,
    required void Function(String?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2D2D2D), width: 1),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        dropdownColor: const Color(0xFF1E1E1E),
        icon: Icon(Icons.arrow_drop_down, color: Colors.grey.shade400),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey.shade500),
          prefixIcon: Icon(icon, color: Colors.grey.shade400),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 16,
          ),
        ),
        items: items.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(item, style: const TextStyle(color: Colors.white)),
          );
        }).toList(),
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }

  Widget _buildMediaButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required File? file,
    required VoidCallback onPressed,
    required Color iconColor,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2D2D2D), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                  ),
                ],
              ),
            ),
            Icon(
              file == null ? Icons.add_circle_outline : Icons.check_circle,
              color: file == null ? Colors.grey : Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}
