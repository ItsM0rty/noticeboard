import 'package:flutter/material.dart';

class FirstAidScreen extends StatelessWidget {
  const FirstAidScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final guides = <_Guide>[
      _Guide('रक्तस्राव रोक्ने', [
        'प्रत्यक्ष दबाब दिनुहोस् र पट्टीले बांध्नुहोस्।',
        'अंगलाई माथि उठाउनुहोस्।',
        'धेरै रगत बगेमा तुरुन्त अस्पताल।',
      ]),
      _Guide('हड्डी भाँचिएको शंका', [
        'चलाउनु हुँदैन, स्थिर राख्नुहोस्।',
        'ठन्डा सेकाई दिनुहोस्।',
        'तुरुन्त उपचार केन्द्र जानुहोस्।',
      ]),
      _Guide('जलाएको अवस्थामा', [
        'थण्डा पानीले १० मिनेट धुनुहोस्।',
        'कुनै क्रिम वा तेल नलगाउनुहोस्।',
        'सफा पट्टीले छोप्नुहोस्।',
      ]),
      _Guide('होस हराएको', [
        'सास चलिरहेको छ कि छैन जाँच्नुहोस्।',
        'सास चलेको छ भने साइडमा सुताउनुहोस्।',
        'एम्बुलेन्स/उपचार सहायता माग्नुहोस्।',
      ]),
      _Guide('आँखा/ग्याँसको जलन', [
        'स्वच्छ पानीले आँखालाई बिस्तारै धुनुहोस्।',
        'हावा लाग्ने ठाउँमा जानुहोस्।',
        'समस्या रहिरहे तुरुन्त स्वास्थ्यकर्मी।',
      ]),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('प्राथमिक उपचार')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: guides.length,
        itemBuilder: (context, index) {
          final g = guides[index];
          return Card(
            child: ExpansionTile(
              title: Text(g.title),
              children: g.steps
                  .map((s) => ListTile(
                        leading: const Icon(Icons.check_circle_outline, color: Colors.lightGreenAccent),
                        title: Text(s),
                      ))
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}

class _Guide {
  final String title;
  final List<String> steps;
  _Guide(this.title, this.steps);
}


