import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/incident.dart';
import '../services/incidents_service.dart';
import 'report_write_screen.dart';

class ReportsListScreen extends StatefulWidget {
  const ReportsListScreen({super.key});

  @override
  State<ReportsListScreen> createState() => _ReportsListScreenState();
}

class _ReportsListScreenState extends State<ReportsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IncidentsService>().fetchIncidents();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('रिपोर्टहरू')),
      body: Consumer<IncidentsService>(
        builder: (context, service, child) {
          if (service.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (service.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                  const SizedBox(height: 12),
                  Text(service.error!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => service.fetchIncidents(),
                    child: const Text('फेरि प्रयास गर्नुहोस्'),
                  )
                ],
              ),
            );
          }
          final items = service.incidents;
          if (items.isEmpty) {
            return Center(child: Text('कुनै रिपोर्ट छैन'));
          }
          return RefreshIndicator(
            onRefresh: () => service.fetchIncidents(),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(8),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final i = items[index];
                final color = _colorFor(i.category);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                            const SizedBox(width: 8),
                            Text(_labelFor(i.category), style: Theme.of(context).textTheme.labelLarge),
                            const Spacer(),
                            Text(DateFormat('MMM dd, hh:mm a').format(i.createdAt), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[500])),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(i.text),
                        if (i.coarseLat != null && i.coarseLon != null) ...[
                          const SizedBox(height: 8),
                          // Tiny map UI placeholder: simple static location row (super simple)
                          Row(
                            children: [
                              const Icon(Icons.map, size: 16, color: Colors.lightBlueAccent),
                              const SizedBox(width: 6),
                              Text('${i.coarseLat!.toStringAsFixed(3)}, ${i.coarseLon!.toStringAsFixed(3)}', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportWriteScreen()));
        },
        icon: const Icon(Icons.add_location_alt),
        label: const Text('रिपोर्ट'),
      ),
    );
  }

  String _labelFor(IncidentCategory c) {
    switch (c) {
      case IncidentCategory.injury:
        return 'घाइते';
      case IncidentCategory.hazard:
        return 'जोखिम';
      case IncidentCategory.blocked:
        return 'अवरोध';
      case IncidentCategory.safe:
        return 'सुरक्षित';
    }
  }

  Color _colorFor(IncidentCategory c) {
    switch (c) {
      case IncidentCategory.injury:
        return Colors.redAccent;
      case IncidentCategory.hazard:
        return Colors.orangeAccent;
      case IncidentCategory.blocked:
        return Colors.amber;
      case IncidentCategory.safe:
        return Colors.green;
    }
  }
}


