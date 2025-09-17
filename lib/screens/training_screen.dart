import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class TrainingScreen extends StatelessWidget {
  final List<Map<String, dynamic>> trainingOptions = [
    {
      'title': 'Earthquake Safety',
      'icon': Icons.home_work,
      'guidelines': [
        {
          'title': 'CDC Earthquake Safety',
          'link': 'https://www.cdc.gov/disasters/earthquakes/index.html',
        },
        {
          'title': 'Ready.gov Earthquakes',
          'link': 'https://www.ready.gov/earthquakes',
        },
      ],
    },
    {
      'title': 'Fire Safety',
      'icon': Icons.local_fire_department,
      'guidelines': [
        {
          'title': 'NFPA Fire Safety',
          'link': 'https://www.nfpa.org/Public-Education',
        },
        {
          'title': 'Red Cross Fire Safety',
          'link': 'https://www.redcross.org/get-help/how-to-prepare-for-emergencies/types-of-emergencies/fire.html',
        },
      ],
    },
    {
      'title': 'Flood Safety',
      'icon': Icons.water_damage,
      'guidelines': [
        {
          'title': 'Ready.gov Floods',
          'link': 'https://www.ready.gov/floods',
        },
        {
          'title': 'CDC Flood Preparedness',
          'link': 'https://www.cdc.gov/nceh/features/flood-safety/index.html',
        },
      ],
    },
    {
      'title': 'First Aid',
      'icon': Icons.medical_services,
      'guidelines': [
        {
          'title': 'Red Cross First Aid',
          'link': 'https://www.redcross.org/take-a-class/first-aid/first-aid-training/first-aid-classes',
        },
        {
          'title': 'Mayo Clinic First Aid',
          'link': 'https://www.mayoclinic.org/first-aid',
        },
      ],
    },
  ];

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    final url = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Could not open link")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(
          'Training Resources',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Horizontal disaster categories
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: trainingOptions.length,
                itemBuilder: (context, index) {
                  final option = trainingOptions[index];
                  return Container(
                    width: 100,
                    margin: EdgeInsets.only(right: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(option['icon'], color: Colors.white, size: 40),
                        SizedBox(height: 8),
                        Text(
                          option['title'],
                          style: TextStyle(color: Colors.white, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 20),
            Text(
              "Guidelines & Resources",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            SizedBox(height: 12),
            // Guidelines list
            Expanded(
              child: ListView.builder(
                itemCount: trainingOptions.length,
                itemBuilder: (context, index) {
                  final option = trainingOptions[index];
                  return Card(
                    color: Colors.grey[900],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(option['icon'], color: Colors.white),
                              SizedBox(width: 10),
                              Text(
                                option['title'],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(
                              option['guidelines'].length,
                                  (i) {
                                final guideline = option['guidelines'][i];
                                return InkWell(
                                  onTap: () =>
                                      _launchUrl(context, guideline['link']),
                                  child: Padding(
                                    padding:
                                    const EdgeInsets.symmetric(vertical: 6),
                                    child: Text(
                                      guideline['title'],
                                      style: TextStyle(
                                        color: Colors.blue[300],
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
