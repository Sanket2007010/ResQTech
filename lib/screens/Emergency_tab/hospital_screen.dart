import 'package:flutter/material.dart';
import '../../services/external_link.dart';

class NearbyHospitalsScreen extends StatelessWidget {
  const NearbyHospitalsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hospital search')),
    body: Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_hospital_outlined, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Live hospital lookup is not configured. Search using an external map; results are not verified by this app.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => openExternal(
                  context,
                  Uri.https('www.google.com', '/maps/search/', {
                    'api': '1',
                    'query': 'hospitals near me',
                  }),
                ),
                child: const Text('Open hospital search'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
