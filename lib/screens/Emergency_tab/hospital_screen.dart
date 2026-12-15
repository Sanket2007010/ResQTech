import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class NearbyHospitalsScreen extends StatelessWidget {
  const NearbyHospitalsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hospital search')),
    body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.local_hospital_outlined, size: 64),
        const SizedBox(height: 16),
        const Text('Live hospital lookup is not configured. Search using an external map; results are not verified by this app.', textAlign: TextAlign.center),
        const SizedBox(height: 16),
        FilledButton(onPressed: () async {
          final opened = await launchUrl(Uri.https('www.google.com', '/maps/search/', {'api':'1','query':'hospitals near me'}), mode: LaunchMode.externalApplication);
          if (!opened && context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open maps.')));
        }, child: const Text('Open hospital search')),
      ],
    ))),
  );
}
