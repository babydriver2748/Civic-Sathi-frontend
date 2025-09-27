import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:civic_sathi/src/models/issue_model.dart';
import 'package:civic_sathi/src/services/api_service.dart';
import 'package:intl/intl.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  // State variables to manage loading, errors, and the list of issues
  bool _isLoading = true;
  String? _errorMessage;
  List<Issue> _issues = [];

  @override
  void initState() {
    super.initState();
    // Fetch the issues from the backend when the screen is first loaded
    _fetchIssues();
  }

  Future<void> _fetchIssues() async {
    final apiService = ApiService();
    try {
      // Make the authenticated GET request to your FastAPI endpoint
      final response = await apiService.get('issues/my-issues/');

      if (response.statusCode == 200) {
        // If successful, parse the JSON response
        final List<dynamic> data = jsonDecode(response.body);
        // Convert the list of JSON maps into a list of Issue objects
        final issues = data.map((json) => Issue.fromJson(json)).toList();
        setState(() {
          _issues = issues;
          _isLoading = false;
        });
      } else {
        // Handle backend errors
        final error = jsonDecode(response.body)['detail'];
        setState(() {
          _errorMessage = error ?? "Failed to load issues.";
          _isLoading = false;
        });
      }
    } catch (e) {
      // Handle network or other exceptions
      setState(() {
        _errorMessage = "An error occurred: $e";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submitted Issues'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _buildBody(), // Use a helper method to build the body
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)));
    }
    if (_issues.isEmpty) {
      return const Center(
        child: Text(
          'You have not submitted any issues yet.',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
      );
    }
    
    // If we have data, display the list of issues
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: _issues.length,
            itemBuilder: (context, index) {
              final issue = _issues[index];
              return _buildIssueCard(issue);
            },
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text(
            'Team Saathi',
            style: TextStyle(fontStyle: FontStyle.italic, color: Colors.white54),
          ),
        ),
      ],
    );
  }

  Widget _buildIssueCard(Issue issue) {
    return Card(
      color: const Color(0xFF2a2a2a),
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showStatusDialog(issue),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                issue.description, // Use the description from the server
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Dept: ${issue.department}', style: const TextStyle(color: Colors.white70)),
                  Text(DateFormat.yMMMd().format(issue.date), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStatusDialog(Issue issue) {
    final statusData = _getStatusData(issue.status);
    showDialog(context: context, builder: (context) => BackdropFilter(filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5), child: AlertDialog(backgroundColor: const Color(0xFF2a2a2a), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), content: Column(mainAxisSize: MainAxisSize.min, children: [ Icon(statusData['icon'], color: statusData['color'], size: 60), const SizedBox(height: 16), Text(issue.description, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)), const SizedBox(height: 24), Text('Status:', style: TextStyle(color: Colors.white.withOpacity(0.7))), const SizedBox(height: 8), Text(statusData['text'], style: TextStyle(color: statusData['color'], fontSize: 22, fontWeight: FontWeight.bold)) ]), actions: [ TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close', style: TextStyle(color: Colors.teal))) ] ) ) );
  }

  Map<String, dynamic> _getStatusData(IssueStatus status) {
    switch (status) {
      case IssueStatus.Pending: return {'text': 'Pending', 'color': Colors.orangeAccent, 'icon': Icons.hourglass_top_rounded};
      case IssueStatus.InProgress: return {'text': 'In Progress', 'color': Colors.blueAccent, 'icon': Icons.construction_rounded};
      case IssueStatus.Resolved: return {'text': 'Resolved', 'color': Colors.greenAccent, 'icon': Icons.check_circle_rounded};
    }
  }
}