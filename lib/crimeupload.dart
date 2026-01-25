import 'package:evidenceprotection/login.dart';
import 'package:evidenceprotection/register.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

class UploadCrimePage extends StatefulWidget {
  const UploadCrimePage({Key? key}) : super(key: key);

  @override
  State<UploadCrimePage> createState() => _UploadCrimePageState();
}

// -------------------- DIO SETUP --------------------
// Make sure you have these variables defined elsewhere in your code
// final dio = Dio();
// final baseurl = "your_base_url_here";
// final loginid = "user_id_here";
// --------------------------------------------------

class _UploadCrimePageState extends State<UploadCrimePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _otherCrimeTypeController = TextEditingController();
  
  String _crimeType = 'Theft';
  String? _selectedCourtId;
  String _selectedCourtName = 'Select Court';
  bool _loading = false;
  bool _showOtherCrimeTypeField = false;
  List<dynamic> court = [];
  bool _courtLoading = true;

  // List of crime types
  final List<String> _crimeTypes = [
    'Theft',
    'Assault',
    'Fraud',
    'Vandalism',
    'Burglary',
    'Cyber Crime',
    'Drug Offense',
    'Harassment',
    'Robbery',
    'Other'
  ];

  // ---------------- POST METHOD ----------------
  Future<void> _submitCrime() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate court selection
    if (_selectedCourtId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please select a court"),
          backgroundColor: Colors.orange[800],
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      // Use custom type if "Other" is selected and a custom type is entered
      String crimeTypeToSubmit = _crimeType;
      if (_crimeType == 'Other' && _otherCrimeTypeController.text.isNotEmpty) {
        crimeTypeToSubmit = _otherCrimeTypeController.text.trim();
      }

      FormData formData = FormData.fromMap({
        "typescrime": crimeTypeToSubmit,
        "Status": _descriptionController.text.trim(),
        "COURTID": _selectedCourtId, // Send court ID to backend
      });

      final response = await dio.post(
        "$baseurl/Crimeapi/$loginid",
        data: formData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Crime reported successfully 🚨"),
            backgroundColor: Colors.green[800],
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Clear all fields
        _descriptionController.clear();
        _otherCrimeTypeController.clear();
        
        // Reset to default values
        setState(() {
          _crimeType = 'Theft';
          _selectedCourtId = null;
          _selectedCourtName = 'Select Court';
          _showOtherCrimeTypeField = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed: ${response.data}"),
            backgroundColor: Colors.red[800],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on DioException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.response?.data.toString() ?? e.message ?? "Error"),
          backgroundColor: Colors.red[800],
          behavior: SnackBarBehavior.floating,
        ),
      );
      print(e);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red[800],
          behavior: SnackBarBehavior.floating,
        ),
      );
      print(e);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> getCourt() async {
    try {
      setState(() => _courtLoading = true);
      final response = await dio.get('$baseurl/Crimeapi/$loginid');
      print("court RESPONSE: ${response.data}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;
        setState(() {
          court = (data is List) ? data : [];
          _courtLoading = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load court')),
        );
        setState(() => _courtLoading = false);
      }
    } catch (e) {
      print("ERROR: $e");
      setState(() => _courtLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading courts: $e'),
          backgroundColor: Colors.red[800],
        ),
      );
    }
  }

  // ---------------- CLEANUP ----------------
  @override
  void dispose() {
    _descriptionController.dispose();
    _otherCrimeTypeController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    getCourt();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF121212),
      appBar: AppBar(
        title: const Text("Report a Crime"),
        centerTitle: true,
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
        actionsIconTheme: IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E1E1E),
              Color(0xFF121212),
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // -------- HEADER --------
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Color(0xFF2D2D2D),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 15,
                        offset: Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.deepPurple.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.report_problem,
                        size: 60,
                        color: Colors.deepPurple[300],
                      ),
                      SizedBox(height: 12),
                      Text(
                        "Report Crime Incident",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Please provide details about the crime incident",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),

                // -------- CRIME TYPE --------
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0xFF2D2D2D),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.grey[800]!,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.category,
                            color: Colors.deepPurple[300],
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Crime Type",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            " *",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.red[400],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: _crimeType,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: Colors.grey[700]!,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: Colors.grey[700]!,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: Colors.deepPurple[400]!,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Color(0xFF3A3A3A),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                        items: _crimeTypes.map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(
                              value,
                              style: TextStyle(
                                fontSize: 15,
                                color: value == 'Other' 
                                  ? Colors.orange[300]
                                  : Colors.grey[300],
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _crimeType = value!;
                            _showOtherCrimeTypeField = (value == 'Other');
                            if (!_showOtherCrimeTypeField) {
                              _otherCrimeTypeController.clear();
                            }
                          });
                        },
                        validator: (value) =>
                            value == null ? "Please select a crime type" : null,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey[300],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        isExpanded: true,
                        icon: Icon(
                          Icons.arrow_drop_down,
                          color: Colors.deepPurple[300],
                        ),
                        dropdownColor: Color(0xFF2D2D2D),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 15),

                // -------- OTHER CRIME TYPE FIELD (Conditional) --------
                if (_showOtherCrimeTypeField)
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: Color(0xFF2D2D2D),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: Colors.orange[800]!.withOpacity(0.5),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.edit,
                              color: Colors.orange[300],
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              "Specify Crime Type",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.orange[300],
                              ),
                            ),
                            Text(
                              " *",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.red[400],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _otherCrimeTypeController,
                          decoration: InputDecoration(
                            hintText: "Enter the crime type...",
                            hintStyle: TextStyle(
                              color: Colors.grey[500],
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.grey[700]!,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.grey[700]!,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.orange[400]!,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: Color(0xFF3A3A3A),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            prefixIcon: Icon(
                              Icons.description,
                              color: Colors.orange[300],
                            ),
                          ),
                          style: TextStyle(
                            color: Colors.white,
                          ),
                          validator: _showOtherCrimeTypeField
                              ? (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please specify the crime type';
                                  }
                                  return null;
                                }
                              : null,
                        ),
                      ],
                    ),
                  ),
                if (_showOtherCrimeTypeField) SizedBox(height: 15),

                // -------- COURT SELECTION --------
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0xFF2D2D2D),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.grey[800]!,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.gavel,
                            color: Colors.blue[300],
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Select Court",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            " *",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.red[400],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      _courtLoading
                          ? Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Color(0xFF3A3A3A),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.blue[300],
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text(
                                    "Loading courts...",
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _selectedCourtId == null
                                      ? Colors.orange[700]!.withOpacity(0.5)
                                      : Colors.grey[700]!,
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                color: Color(0xFF3A3A3A),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedCourtId,
                                  hint: Container(
                                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.gavel,
                                          color: Colors.grey[500],
                                          size: 20,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          _selectedCourtName,
                                          style: TextStyle(
                                            color: Colors.grey[500],
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  items: court.map<DropdownMenuItem<String>>((courtItem) {
                                    // Assuming your court data structure is like:
                                    // {id: 15, name: ramaswami, Phone: 7578698, Email: ram31@gmail.com, Address: admin, court: 14}
                                    String courtId = courtItem['id']?.toString() ?? '';
                                    String courtName = courtItem['name']?.toString() ?? 'Unknown Court';
                                    String courtInfo = courtItem['court']?.toString() ?? '';
                                    
                                    String displayName = '$courtName${courtInfo.isNotEmpty ? ' (Court: $courtInfo)' : ''}';
                                    
                                    return DropdownMenuItem<String>(
                                      value: courtId,
                                      child: Container(
                                        padding: EdgeInsets.symmetric(vertical: 8),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.only(left: 10.0,top: 7),
                                              child: Text(
                                                displayName,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                            if (courtItem['Address'] != null && courtItem['Address'].toString().isNotEmpty)
                                              Padding(
                                                padding: EdgeInsets.only(top: 4),
                                                
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (String? value) {
                                    if (value != null) {
                                      var selectedCourt = court.firstWhere(
                                        (courtItem) => courtItem['id']?.toString() == value,
                                        orElse: () => {},
                                      );
                                      
                                      String courtName = selectedCourt['name']?.toString() ?? 'Unknown Court';
                                      String courtInfo = selectedCourt['court']?.toString() ?? '';
                                      
                                      setState(() {
                                        _selectedCourtId = value;
                                        _selectedCourtName = '$courtName${courtInfo.isNotEmpty ? ' (Court: $courtInfo)' : ''}';
                                      });
                                    }
                                  },
                                  isExpanded: true,
                                  icon: Icon(
                                    Icons.arrow_drop_down,
                                    color: Colors.blue[300],
                                  ),
                                  dropdownColor: Color(0xFF2D2D2D),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                      if (court.isEmpty && !_courtLoading)
                        Padding(
                          padding: EdgeInsets.only(top: 8),
                          child: Text(
                            "No courts available. Please try again later.",
                            style: TextStyle(
                              color: Colors.orange[300],
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: 15),

                // -------- DESCRIPTION --------
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0xFF2D2D2D),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.grey[800]!,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.description,
                            color: Colors.deepPurple[300],
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            "Description",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            " *",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.red[400],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 10),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          hintText: "Describe the incident in detail...",
                          hintStyle: TextStyle(
                            color: Colors.grey[500],
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: Colors.grey[700]!,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: Colors.grey[700]!,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: Colors.deepPurple[400]!,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Color(0xFF3A3A3A),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        maxLines: 6,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                        validator: (value) =>
                            value!.isEmpty ? "Description is required" : null,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 25),

                // -------- SUBMIT BUTTON --------
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.5),
                        blurRadius: 15,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _loading ? null : _submitCrime,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                    ),
                    child: _loading
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.send,
                                size: 20,
                              ),
                              SizedBox(width: 10),
                              Text(
                                "SUBMIT REPORT",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                SizedBox(height: 10),

                // -------- INFO TEXT --------
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    "* All reports are confidential and will be reviewed by authorities",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // -------- SECURITY BADGE --------
                Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.grey[900]!.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.green[800]!.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.security,
                        color: Colors.green[400],
                        size: 18,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Your report is encrypted and securely transmitted",
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 12,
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
      ),
    );
  }
}