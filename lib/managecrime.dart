import 'package:evidenceprotection/Collectevidence.dart';
import 'package:evidenceprotection/login.dart';
import 'package:evidenceprotection/register.dart' hide dio;
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';

class ManageCrimeDetails extends StatefulWidget {
  const ManageCrimeDetails({super.key});

  @override
  State<ManageCrimeDetails> createState() => _ManageCrimeDetailsState();
}

class _ManageCrimeDetailsState extends State<ManageCrimeDetails> {
  List<dynamic> crimes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getCrimes();
  }

  Future<void> getCrimes() async {
    try {
      final response = await dio.get('$baseurl/evidence/$loginid');
      print("CRIMES RESPONSE: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        setState(() {
          crimes = (data is List) ? data : [];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load crime details')),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      print("ERROR: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF121212),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFBB86FC)),
        ),
      );
    }

    if (crimes.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF121212),
        appBar: AppBar(
          title: const Text("Crime Details"),
          backgroundColor: const Color(0xFF1E1E1E),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.assignment_outlined,
                size: 80,
                color: Colors.grey.shade600,
              ),
              const SizedBox(height: 20),
              const Text(
                "No crime details available",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                "Add your first crime case",
                style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Crime Details"),
        backgroundColor: const Color(0xFF1E1E1E),
        centerTitle: true,
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: crimes.length,
        itemBuilder: (context, index) {
          final crime = crimes[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF2D2D2D), width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Crime ID Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D2D2D),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.fingerprint,
                          color: Colors.blue.shade400,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "CRIME ID: ${crime['id'] ?? 'N/A'}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Crime Details
                  _crimeDetail(
                    icon: Icons.description_outlined,
                    title: "Type of Crime",
                    value: crime['typescrime'],
                  ),
                  const Divider(color: Color(0xFF2D2D2D), height: 24),

                  _crimeDetail(
                    icon: Icons.abc,
                    title: "Evidence",
                    value: crime['evidence'],
                  ),
                  const Divider(color: Color(0xFF2D2D2D), height: 24),

                  // Image
                  if (crime['Img'] != null && crime['Img'] != '')
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Evidence Image",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: const Color(0xFF2D2D2D),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              '$baseurl${crime['Img']}',
                              fit: BoxFit.cover,
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                        value:
                                            loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                            : null,
                                        color: const Color(0xFFBB86FC),
                                      ),
                                    );
                                  },
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Icon(
                                    Icons.broken_image,
                                    color: Colors.grey,
                                    size: 40,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        const Divider(color: Color(0xFF2D2D2D), height: 24),
                      ],
                    ),

                  // Video
                  if (crime['video'] != null && crime['video'] != '')
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Evidence Video",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () async {
                            final url = '$baseurl${crime['video']}';
                            await launchUrl(
                              Uri.parse(url),
                              mode: LaunchMode.externalApplication,
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D2D2D),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.blue.shade700,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.play_circle_filled,
                                  color: Colors.blue.shade400,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Watch Evidence Video",
                                        style: TextStyle(
                                          color: Colors.blue.shade300,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        "Tap to open",
                                        style: TextStyle(
                                          color: Colors.grey.shade400,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.open_in_new,
                                  color: Colors.blue.shade400,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(color: Color(0xFF2D2D2D), height: 24),
                      ],
                    ),

                  _crimeDetail(
                    icon: Icons.gavel_outlined,
                    title: "Accused",
                    value: crime['aquest'],
                  ),
                  const Divider(color: Color(0xFF2D2D2D), height: 24),

                  _crimeDetail(
                    icon: Icons.person_outline,
                    title: "Victim",
                    value: crime['victim'],
                  ),
                  const Divider(color: Color(0xFF2D2D2D), height: 24),

                  // Status with colored chip
                  Row(
                    children: [
                      Icon(
                        Icons.circle_outlined,
                        color: _getStatusColor(crime['status']),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Status: ",
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                            crime['status'],
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _getStatusColor(crime['status']),
                          ),
                        ),
                        child: Text(
                          crime['status']?.toString() ?? "N/A",
                          style: TextStyle(
                            color: _getStatusColor(crime['status']),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                ],
              ),
            ), 
          );
        },
      ),
    );
  }

  Widget _crimeDetail({
    required IconData icon,
    required String title,
    required dynamic value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment .start,
      children: [
        Icon(icon, color: Colors.grey.shade500, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                value?.toString() ?? "N/A",
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(dynamic status) {
    final statusStr = status?.toString().toLowerCase() ?? '';
    if (statusStr.contains('pending')) return Colors.orange;
    if (statusStr.contains('active') || statusStr.contains('open'))
      return Colors.blue;
    if (statusStr.contains('closed') || statusStr.contains('solved'))
      return Colors.green;
    if (statusStr.contains('rejected') || statusStr.contains('cancelled'))
      return Colors.red;
    return Colors.grey;
  }
}
