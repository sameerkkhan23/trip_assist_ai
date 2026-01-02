import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:trip_assist_ai/providers/app_provider.dart';

class NewItineraryScreen extends StatefulWidget {
  const NewItineraryScreen({super.key});

  @override
  State<NewItineraryScreen> createState() => _NewItineraryScreenState();
}

class _NewItineraryScreenState extends State<NewItineraryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _destinationController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  String? _travelerType;
  bool _isUploading = false;

  // State for platform-aware file handling
  String? _fileName;
  Uint8List? _fileBytes;
  String? _filePath;

  Future<void> _pickDate(bool isStartDate) async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null) {
      setState(() {
        if (isStartDate) {
          _startDate = pickedDate;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null; // Reset end date if it's before the new start date
          }
        } else {
          _endDate = pickedDate;
        }
      });
    }
  }

  Future<void> _pickFile() async {
    // Request file bytes on web, path on other platforms
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'csv', 'json'],
      withData: kIsWeb,
    );

    if (result != null) {
      setState(() {
        _fileName = result.files.single.name;
        if (kIsWeb) {
          _fileBytes = result.files.single.bytes; // Store bytes for web
          _filePath = null;
        } else {
          _filePath = result.files.single.path; // Store path for mobile
          _fileBytes = null;
        }
      });
    }
  }

  Future<void> _uploadItinerary() async {
    if (_formKey.currentState!.validate()) {
      if (_startDate == null || _endDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select both a start and end date.'), backgroundColor: Colors.red),
        );
        return;
      }
      // Check if a file has been selected, regardless of platform
      if (_fileName == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an itinerary file.'), backgroundColor: Colors.red),
        );
        return;
      }
      setState(() {
        _isUploading = true;
      });

      try {
        await Provider.of<AppProvider>(context, listen: false).uploadItinerary(
          title: _titleController.text,
          destination: _destinationController.text,
          startDate: _startDate!,
          endDate: _endDate!,
          travelerType: _travelerType!,
          description: _descriptionController.text,
          fileName: _fileName!,
          fileBytes: _fileBytes, // Will be null on mobile
          filePath: _filePath,   // Will be null on web
        );

        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Itinerary uploaded successfully!'), backgroundColor: Colors.green),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Upload failed: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isUploading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Itinerary'),
        backgroundColor: const Color(0xFF00796B),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildCard(
              child: TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Trip Title *', border: InputBorder.none),
                validator: (value) => value!.isEmpty ? 'Please enter a title' : null,
              ),
            ),
            _buildCard(
              child: TextFormField(
                controller: _destinationController,
                decoration: const InputDecoration(labelText: 'Destination *', border: InputBorder.none, prefixIcon: Icon(Icons.location_on_outlined)),
                validator: (value) => value!.isEmpty ? 'Please enter a destination' : null,
              ),
            ),
            _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Travel Dates *', style: TextStyle(color: Colors.grey)),
                  Row(
                    children: [
                      Expanded(child: _buildDateSelector('Start Date', _startDate, () => _pickDate(true))),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text('-'),
                      ),
                      Expanded(child: _buildDateSelector('End Date', _endDate, () => _pickDate(false))),
                    ],
                  ),
                ],
              ),
            ),
             _buildCard(
              child: DropdownButtonFormField<String>(
                value: _travelerType,
                decoration: const InputDecoration(labelText: 'Traveler Type', border: InputBorder.none, prefixIcon: Icon(Icons.people_outline)),
                items: ['Solo', 'Family', 'Business'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (newValue) {
                  setState(() {
                    _travelerType = newValue;
                  });
                },
                validator: (value) => value == null ? 'Please select a traveler type' : null,
              ),
            ),
            _buildCard(
              child: TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description', border: InputBorder.none, alignLabelWithHint: true),
                maxLines: 3,
              ),
            ),
            _buildCard(
              padding: EdgeInsets.zero, // Remove padding to allow InkWell to fill the card
              child: InkWell(
                onTap: _pickFile,
                borderRadius: BorderRadius.circular(12), // Match card's border radius
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _fileName == null // Use _fileName to check if a file is selected
                      ? const Column(
                          children: [
                            Icon(Icons.cloud_upload_outlined, size: 50, color: Colors.grey),
                            SizedBox(height: 8),                          
                            Text('Choose Itinerary File'),
                            Text('PDF, CSV, JSON (Max 10MB)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        )
                      : Row(
                          children: [
                            const Icon(Icons.insert_drive_file, color: Colors.green, size: 40),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                _fileName!, // Display the file name
                                style: const TextStyle(fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_isUploading)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton.icon(
                icon: const Icon(Icons.cloud_upload, color: Colors.white),
                onPressed: _uploadItinerary,
                label: const Text('Upload Itinerary', style: TextStyle(color: Colors.white, fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00796B),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                'Supports PDF, CSV, JSON files up to 10MB. AI will analyze your file.',
                style: TextStyle(fontSize: 12, color: Colors.orangeAccent),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child, EdgeInsets padding = const EdgeInsets.all(16.0)}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }

  Widget _buildDateSelector(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: const InputDecoration(
          border: InputBorder.none,
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
            const SizedBox(width: 8),
            Text(date == null ? label : DateFormat.yMMMd().format(date)),
          ],
        ),
      ),
    );
  }
}
