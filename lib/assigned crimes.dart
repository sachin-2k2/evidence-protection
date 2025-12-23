import 'package:evidenceprotection/Collectevidence.dart';
import 'package:evidenceprotection/login.dart';
import 'package:evidenceprotection/register.dart' hide dio;
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class AssignedEvidence extends StatefulWidget {
  const AssignedEvidence({super.key});

  @override
  State<AssignedEvidence> createState() => _AssignedEvidenceState();
}

class _AssignedEvidenceState extends State<AssignedEvidence> {
  List<dynamic> crimes = [];
  bool isLoading = true;

  // ===================
  // FETCH CRIMES
  // ===================
  Future<void> getCrimes() async {
    try {
      final response = await dio.get('$baseurl/crime/$loginid');
      print("CRIMES RESPONSE: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          crimes = response.data is List ? response.data : [];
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Something went wrong')));
    }
  }

  @override
  void initState() {
    super.initState();
    getCrimes();
  }

  // ===================
  // UI
  // ===================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Assigned Evidence"),
        backgroundColor: const Color(0xFF1E1E1E),
        centerTitle: true,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFBB86FC),
              ),
            )
          : crimes.isEmpty
              ? Center(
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
                        "No Assigned Crimes",
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "You haven't been assigned any crimes yet",
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: crimes.length,
                  itemBuilder: (context, index) {
                    final crime = crimes[index];
                    final statusColor = _getStatusColor(crime['Status']);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF2D2D2D),
                          width: 1,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            // Icon Section
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade800.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.assignment_outlined,
                                color: Colors.blue.shade400,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Crime Details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Crime Number
                                  Text(
                                    "Crime #${crime['crimeno'] ?? 'N/A'}",
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Crime Type
                                  Text(
                                    crime['typescrime']?.toString() ?? "N/A",
                                    style: TextStyle(
                                      color: Colors.grey.shade300,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  // Status Chip
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: statusColor,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.circle,
                                          color: statusColor,
                                          size: 8,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          crime['Status']?.toString() ?? "N/A",
                                          style: TextStyle(
                                            color: statusColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Add Evidence Button
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFFBB86FC),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => CollectEvidencePage(cid: crime['id'])
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.add,
                                  color: Colors.black,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Color _getStatusColor(dynamic status) {
    final statusStr = status?.toString().toLowerCase() ?? '';
    if (statusStr.contains('pending') || statusStr.contains('new')) {
      return Colors.orange;
    }
    if (statusStr.contains('active') || statusStr.contains('in progress')) {
      return Colors.blue;
    }
    if (statusStr.contains('closed') || statusStr.contains('completed')) {
      return Colors.green;
    }
    if (statusStr.contains('rejected') || statusStr.contains('cancelled')) {
      return Colors.red;
    }
    return Colors.grey;
  }
}