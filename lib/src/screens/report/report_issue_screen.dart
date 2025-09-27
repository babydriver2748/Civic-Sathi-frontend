import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:civic_sathi/src/widgets/report_field_tile.dart';
import 'package:civic_sathi/src/widgets/custom_button.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
// --- Import our ApiService ---
import 'package:civic_sathi/src/services/api_service.dart';

enum FieldState { empty, completed }

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key});
  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  FieldState _photoState = FieldState.empty;
  String _photoPathForDisplay = "";
  XFile? _photoFile;

  FieldState _descriptionState = FieldState.empty;
  String _descriptionText = "Max 100 characters";

  FieldState _audioState = FieldState.empty;
  String? _audioFileFullPath;

  FieldState _departmentState = FieldState.empty;
  String _selectedDepartment = "Select a department";
  
  Position? _currentPosition;

  final _audioRecorder = FlutterSoundRecorder();

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location services are disabled.')));
      return false;
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {   
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permissions are denied.')));
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Location permissions are permanently denied.')));
      return false;
    }
    return true;
  }

  Future<void> _handleTakePhoto() async {
    final hasPermission = await _handleLocationPermission();
    if (!hasPermission) return;
    try {
      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      setState(() => _currentPosition = position);
      if (!mounted) return;
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
      if (image != null) {
        setState(() {
          _photoState = FieldState.completed;
          _photoFile = image;
          _photoPathForDisplay = image.name;
        });
      }
    } catch (e) {
      debugPrint("Error getting location or photo: $e");
    }
  }

  Future<void> _handleTextDescription() async {
    final result = await showDialog<String>(context: context, builder: (context) => _TextDescriptionDialog(initialText: _descriptionText == "Max 100 characters" ? "" : _descriptionText));
    if (result != null && result.isNotEmpty) { setState(() { _descriptionState = FieldState.completed; _descriptionText = result; }); }
  }
  
  Future<void> _handleAudioRecording() async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => _AudioRecordingDialog(recorder: _audioRecorder),
    );
     if (result != null) { setState(() { _audioState = FieldState.completed; _audioFileFullPath = result; }); }
  }

  void _handleDepartmentSelection() {
     final departments = ['Road', 'Electricity', 'Sanitation', 'Water', 'Other'];
     showDialog(context: context, builder: (context) => AlertDialog(backgroundColor: const Color(0xFF2a2a2a), title: const Text('Select Department', style: TextStyle(color: Colors.white)), content: SizedBox(width: double.minPositive, child: ListView.builder(shrinkWrap: true, itemCount: departments.length, itemBuilder: (context, index) { return ListTile(title: Text(departments[index], style: const TextStyle(color: Colors.white70)), onTap: () { setState(() { _departmentState = FieldState.completed; _selectedDepartment = departments[index]; }); Navigator.of(context).pop(); }, ); }, ), ), ) );
  }

  // --- THIS IS THE FINAL, CORRECT SUBMIT METHOD ---
  Future<void> _handleSubmit() async {
    if (_photoFile == null || _audioFileFullPath == null || _currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Photo, audio, and location are required.")));
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final apiService = ApiService();

    try {
      // Prepare the text data for the multipart request
      final Map<String, String> body = {
        'description': _descriptionText,
        'department': _selectedDepartment,
        'latitude': _currentPosition!.latitude.toString(),
        'longitude': _currentPosition!.longitude.toString(),
      };

      // Make the real multipart request to your FastAPI backend
      final response = await apiService.multipartPost(
        'issues/report/', // Your FastAPI endpoint
        body,
        _photoFile!.path,
        _audioFileFullPath!,
      );
      
      // Hide the loading circle
      if (mounted) Navigator.of(context).pop();

      if (response.statusCode == 200) { // FastAPI returns 200 for success by default
        _showSuccessDialog();
      } else {
        // Read the error message from the backend
        final responseBody = await response.stream.bytesToString();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Submission failed: $responseBody")),
        );
      }

    } catch (e) {
      // Handle network or other exceptions
      if (mounted) Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("An error occurred: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isAllFieldsCompleted = _photoState == FieldState.completed &&
        _descriptionState == FieldState.completed &&
        _audioState == FieldState.completed &&
        _departmentState == FieldState.completed;
    return Scaffold(
      appBar: AppBar(title: const Text('Report a New Issue'), backgroundColor: Colors.transparent, elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ReportFieldTile(
              title: "Take Picture & Get Location",
              subtitle: _currentPosition != null 
                  ? "Location: ${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)}"
                  : "This will capture the issue's geo-location",
              icon: Icons.camera_alt_outlined,
              isCompleted: _photoState == FieldState.completed,
              onTap: _handleTakePhoto,
            ),
            ReportFieldTile(title: "Text Description", subtitle: _descriptionText, icon: Icons.description_outlined, isCompleted: _descriptionState == FieldState.completed, onTap: _handleTextDescription),
            ReportFieldTile(
              title: "Audio Recording",
              subtitle: _audioState == FieldState.completed ? "Audio recorded" : "Max 1 minute voice note",
              icon: Icons.mic_none_outlined,
              isCompleted: _audioState == FieldState.completed,
              onTap: _handleAudioRecording,
            ),
            ReportFieldTile(title: "Department", subtitle: _selectedDepartment, icon: Icons.business_outlined, isCompleted: _departmentState == FieldState.completed, onTap: _handleDepartmentSelection),
            const SizedBox(height: 40),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: isAllFieldsCompleted 
                  ? CustomButton(text: "Submit Issue", onPressed: _handleSubmit) 
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
  
  void _showSuccessDialog() {
    showDialog(context: context, barrierDismissible: false, builder: (BuildContext context) { return BackdropFilter(filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), child: Dialog(backgroundColor: const Color(0xFF2a2a2a), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), child: Padding(padding: const EdgeInsets.symmetric(vertical: 40.0, horizontal: 24.0), child: Column(mainAxisSize: MainAxisSize.min, children: [ TweenAnimationBuilder(tween: Tween<double>(begin: 0, end: 1), duration: const Duration(milliseconds: 600), curve: Curves.elasticOut, builder: (context, value, child) { return Transform.scale(scale: value, child: const Icon(Icons.check_circle, color: Colors.green, size: 100)); }, ), const SizedBox(height: 24), const Text('Issue Sent Successfully!', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)) ] ) ) ) ); } );
    Future.delayed(const Duration(seconds: 3), () { if(mounted) { Navigator.of(context).pop(); Navigator.of(context).pop(); } });
  }
}

class _TextDescriptionDialog extends StatefulWidget { final String initialText; const _TextDescriptionDialog({required this.initialText}); @override State<_TextDescriptionDialog> createState() => _TextDescriptionDialogState(); }
class _TextDescriptionDialogState extends State<_TextDescriptionDialog> { late TextEditingController _controller; @override void initState() { super.initState(); _controller = TextEditingController(text: widget.initialText); } @override void dispose() { _controller.dispose(); super.dispose(); } @override Widget build(BuildContext context) { return AlertDialog(backgroundColor: const Color(0xFF2a2a2a), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), title: const Text('Describe the Issue', style: TextStyle(color: Colors.white)), content: TextField(controller: _controller, maxLength: 100, maxLines: 3, autofocus: true, style: const TextStyle(color: Colors.white70), decoration: InputDecoration(hintText: "Enter details here...", hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)), counterStyle: const TextStyle(color: Colors.white70))), actions: [ IconButton(icon: const Icon(Icons.check_circle, color: Colors.green, size: 35), onPressed: () => Navigator.of(context).pop(_controller.text)) ] ); } }

class _AudioRecordingDialog extends StatefulWidget {
  final FlutterSoundRecorder recorder;
  const _AudioRecordingDialog({required this.recorder});
  @override
  State<_AudioRecordingDialog> createState() => __AudioRecordingDialogState();
}
class __AudioRecordingDialogState extends State<_AudioRecordingDialog> {
  bool _isRecorderInitialized = false;
  bool _isRecording = false;
  final String _filePath = 'temp_audio.aac';

  @override
  void initState() {
    super.initState();
    _initializeRecorder();
  }

  Future<void> _initializeRecorder() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      throw RecordingPermissionException('Microphone permission not granted');
    }
    await widget.recorder.openRecorder();
    await widget.recorder.setSubscriptionDuration(const Duration(milliseconds: 100));
    setState(() {
      _isRecorderInitialized = true;
    });
  }

  @override
  void dispose() {
    widget.recorder.closeRecorder();
    super.dispose();
  }

  Future<void> _startRecording() async {
    if (!_isRecorderInitialized) return;
    final tempDir = await getTemporaryDirectory();
    final path = '${tempDir.path}/$_filePath';
    await widget.recorder.startRecorder(toFile: path);
    setState(() => _isRecording = true);
  }

  Future<void> _stopRecording() async {
    if (!_isRecorderInitialized) return;
    final path = await widget.recorder.stopRecorder();
    setState(() => _isRecording = false);
    if (path != null) {
      Navigator.of(context).pop(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF2a2a2a),
      title: const Text('Record Audio', style: TextStyle(color: Colors.white)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StreamBuilder<RecordingDisposition>(
            stream: widget.recorder.onProgress,
            builder: (context, snapshot) {
              final duration = snapshot.hasData ? snapshot.data!.duration : Duration.zero;
              String twoDigits(int n) => n.toString().padLeft(2, '0');
              final twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
              final twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
              return Text(
                '$twoDigitMinutes:$twoDigitSeconds',
                style: const TextStyle(fontSize: 48, color: Colors.white),
              );
            },
          ),
          const SizedBox(height: 20),
          if (!_isRecording)
             IconButton(
               icon: const Icon(Icons.mic, color: Colors.red, size: 45), 
               onPressed: _isRecorderInitialized ? _startRecording : null,
             )
          else
            IconButton(
              icon: const Icon(Icons.stop_circle_outlined, color: Colors.white, size: 45), 
              onPressed: _isRecorderInitialized ? _stopRecording : null,
            )
        ],
      ),
    );
  }
}