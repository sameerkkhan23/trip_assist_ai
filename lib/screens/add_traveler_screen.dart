import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trip_assist_ai/models/itinerary.dart';
import 'package:trip_assist_ai/providers/app_provider.dart';

class AddTravelerScreen extends StatefulWidget {
  final Itinerary itinerary;
  const AddTravelerScreen({super.key, required this.itinerary});

  @override
  State<AddTravelerScreen> createState() => _AddTravelerScreenState();
}

class _AddTravelerScreenState extends State<AddTravelerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _languageController = TextEditingController();
  final _otpController = TextEditingController();
  bool _isPrimary = false;
  bool _isSaving = false;
  bool _otpSent = false;
  bool _isSendingOtp = false;

  Country _selectedCountry = Country.worldWide;

  @override
  void initState() {
    super.initState();
    _selectedCountry = Country.parse('IN');
  }

  Future<void> _sendOtp() async {
    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a phone number first.'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() {
      _isSendingOtp = true;
    });

    try {
      final fullPhoneNumber = '+${_selectedCountry.phoneCode}${_phoneController.text}';
      // This method will be created in the next steps
      await Provider.of<AppProvider>(context, listen: false).sendTravelerOtp(fullPhoneNumber);
      
      setState(() {
        _otpSent = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent to the traveler\'s phone!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending OTP: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSendingOtp = false;
        });
      }
    }
  }

  Future<void> _submitTraveler() async {
    if (_formKey.currentState!.validate()) {
       if (!_otpSent || _otpController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please verify the phone number with OTP before saving.'), backgroundColor: Colors.orange),
        );
        return;
      }

      setState(() {
        _isSaving = true;
      });

      try {
        // The addTraveler method will be updated in the next steps to accept an OTP
        await Provider.of<AppProvider>(context, listen: false).addTraveler(
          itineraryId: widget.itinerary.id,
          name: _nameController.text,
          phone: '+${_selectedCountry.phoneCode}${_phoneController.text}',
          email: _emailController.text,
          language: _languageController.text,
          isPrimary: _isPrimary,
          otp: _otpController.text,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Traveler Saved!'), backgroundColor: Colors.green),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final purpleColor = Colors.deepPurple.shade300;

    return Scaffold(
      backgroundColor: const Color(0xFFF0EAF8), // A very light purple
      appBar: AppBar(
        title: const Text('Add New Traveler', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(widget.itinerary.title, style: TextStyle(color: purpleColor, fontSize: 18, fontWeight: FontWeight.w500)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 10,
                    )
                  ]
                ),
                child: Column(
                  children: [
                    _buildTextFormField(
                      controller: _nameController,
                      labelText: 'Full Name *',
                      prefixIcon: Icons.person_outline,
                      iconColor: purpleColor
                    ),
                    const SizedBox(height: 16),
                    _buildPhoneFormField(iconColor: purpleColor),
                    const SizedBox(height: 16),
                    if (_otpSent)
                      _buildTextFormField(
                        controller: _otpController,
                        labelText: 'Verification OTP *',
                        prefixIcon: Icons.sms_outlined,
                        iconColor: purpleColor,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'OTP is required';
                          }
                          return null;
                        },
                      ),
                    if(_otpSent) const SizedBox(height: 16),
                    _buildTextFormField(
                      controller: _emailController,
                      labelText: 'Email (Optional)',
                      prefixIcon: Icons.email_outlined,
                      iconColor: purpleColor,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => null, // Optional
                    ),
                    const SizedBox(height: 16),
                    _buildTextFormField(
                      controller: _languageController,
                      labelText: 'Language (Optional)',
                      prefixIcon: Icons.language_outlined,
                      iconColor: purpleColor,
                      validator: (value) => null, // Optional
                    ),
                    const SizedBox(height: 16),
                    _buildPrimaryContactSwitch(activeColor: purpleColor),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              if (_isSaving)
                const CircularProgressIndicator()
              else
                ElevatedButton.icon(
                  icon: const Icon(Icons.person_add_alt_1, color: Colors.white, size: 20),
                  onPressed: _submitTraveler,
                  label: const Text('Add Traveler', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: purpleColor,
                    padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 5,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String labelText,
    required IconData prefixIcon,
    required Color iconColor,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        hintText: labelText,
        prefixIcon: Icon(prefixIcon, color: iconColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
      ),
      keyboardType: keyboardType,
      validator: validator ?? (value) => value!.isEmpty ? 'This field is required' : null,
    );
  }

  Widget _buildPhoneFormField({required Color iconColor}) {
    return Column(
      children: [
        Row(
          children: [
            InkWell(
              onTap: () {
                showCountryPicker(
                  context: context,
                  countryListTheme: CountryListThemeData(
                    bottomSheetHeight: 500,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  onSelect: (Country country) {
                    setState(() {
                      _selectedCountry = country;
                    });
                  },
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Text(_selectedCountry.flagEmoji),
                    const SizedBox(width: 4),
                    Text('+${_selectedCountry.phoneCode}'),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  hintText: 'Phone *',
                  prefixIcon: Icon(Icons.phone_outlined, color: iconColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  filled: true,
                  fillColor: const Color(0xFFF8F9FA),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) => value!.isEmpty ? 'Phone number is required' : null,
                onChanged: (value) {
                  // Re-render to show/hide send otp button
                  setState(() {});
                },
              ),
            ),
          ],
        ),
        if (_phoneController.text.isNotEmpty && !_otpSent)
          Align(
            alignment: Alignment.centerRight,
            child: _isSendingOtp
                ? const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  )
                : TextButton(
                    onPressed: _sendOtp,
                    child: const Text('Send OTP'),
                  ),
          )
      ],
    );
  }

  Widget _buildPrimaryContactSwitch({required Color activeColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.star_border, color: activeColor, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Primary Contact', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Receives all trip updates', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: _isPrimary,
            onChanged: (bool value) {
              setState(() {
                _isPrimary = value;
              });
            },
            activeColor: activeColor,
          ),
        ],
      ),
    );
  }
}
