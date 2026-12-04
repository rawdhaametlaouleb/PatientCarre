import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AppointmentPage extends StatefulWidget {
  final String token;

  const AppointmentPage({
    super.key,
    required this.token,
  });

  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> {
  static const String appointmentsUrl =
      'http://10.0.2.2:8081/api/appointments';
  static const String patientsUrl =
      'http://10.0.2.2:8081/api/patients';
  static const String doctorsUrl =
      'http://10.0.2.2:8081/api/doctors';

  List<dynamic> appointments = [];
  List<dynamic> patients = [];
  List<dynamic> doctors = [];

  bool isLoading = true;

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ${widget.token}',
  };

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final responses = await Future.wait([
        http.get(Uri.parse(appointmentsUrl), headers: headers),
        http.get(Uri.parse(patientsUrl), headers: headers),
        http.get(Uri.parse(doctorsUrl), headers: headers),
      ]);

      if (responses.any((r) => r.statusCode != 200)) {
        throw Exception('Erreur de chargement des données');
      }

      if (!mounted) return;
      setState(() {
        appointments = jsonDecode(responses[0].body);
        patients = jsonDecode(responses[1].body);
        doctors = jsonDecode(responses[2].body);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  String patientName(String id) {
    final matches = patients.where((p) => p['id'].toString() == id);
    if (matches.isEmpty) return 'Patient inconnu';
    return '${matches.first['prenom']} ${matches.first['nom']}';
  }

  String doctorName(String id) {
    final matches = doctors.where((d) => d['id'].toString() == id);
    if (matches.isEmpty) return 'Médecin inconnu';
    return 'Dr ${matches.first['prenom']} ${matches.first['nom']}';
  }

  Future<void> addAppointment() async {
    if (patients.isEmpty || doctors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ajoutez d’abord un patient et un médecin'),
        ),
      );
      return;
    }

    String? patientId;
    String? doctorId;
    String? date;
    String? heure;
    final motifController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Nouveau rendez-vous'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: patientId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Patient',
                        ),
                        items: patients.map<DropdownMenuItem<String>>((p) {
                          return DropdownMenuItem(
                            value: p['id'].toString(),
                            child: Text(
                              '${p['prenom']} ${p['nom']}',
                            ),
                          );
                        }).toList(),
                        onChanged: (v) {
                          setDialogState(() => patientId = v);
                        },
                        validator: (v) =>
                        v == null ? 'Choisissez un patient' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: doctorId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Médecin',
                        ),
                        items: doctors.map<DropdownMenuItem<String>>((d) {
                          return DropdownMenuItem(
                            value: d['id'].toString(),
                            child: Text(
                              'Dr ${d['prenom']} ${d['nom']}',
                            ),
                          );
                        }).toList(),
                        onChanged: (v) {
                          setDialogState(() => doctorId = v);
                        },
                        validator: (v) =>
                        v == null ? 'Choisissez un médecin' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          hintText: 'Choisir une date',
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        controller: TextEditingController(text: date ?? ''),
                        validator: (_) =>
                        date == null ? 'Choisissez une date' : null,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2035),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              date =
                              '${picked.year.toString().padLeft(4, '0')}-'
                                  '${picked.month.toString().padLeft(2, '0')}-'
                                  '${picked.day.toString().padLeft(2, '0')}';
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Heure',
                          hintText: 'Choisir une heure',
                          prefixIcon: Icon(Icons.access_time),
                        ),
                        controller: TextEditingController(text: heure ?? ''),
                        validator: (_) =>
                        heure == null ? 'Choisissez une heure' : null,
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );
                          if (picked != null) {
                            setDialogState(() {
                              heure =
                              '${picked.hour.toString().padLeft(2, '0')}:'
                                  '${picked.minute.toString().padLeft(2, '0')}';
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: motifController,
                        decoration: const InputDecoration(
                          labelText: 'Motif',
                          prefixIcon: Icon(Icons.notes),
                        ),
                        validator: (v) =>
                        v == null || v.trim().isEmpty
                            ? 'Entrez le motif'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: const Text('Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true) {
      try {
        final response = await http.post(
          Uri.parse(appointmentsUrl),
          headers: headers,
          body: jsonEncode({
            'patientId': patientId,
            'doctorId': doctorId,
            'date': date,
            'heure': heure,
            'motif': motifController.text.trim(),
          }),
        );

        if (response.statusCode == 200 ||
            response.statusCode == 201) {
          await loadData();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Rendez-vous ajouté avec succès'),
            ),
          );
        } else {
          throw Exception('Erreur ${response.statusCode}');
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }

    motifController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        title: const Text('Rendez-vous'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF245C42),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : appointments.isEmpty
          ? const Center(child: Text('Aucun rendez-vous trouvé'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          final a = appointments[index];
          return Card(
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFE4F3EA),
                child: Icon(
                  Icons.calendar_month,
                  color: Color(0xFF25845A),
                ),
              ),
              title: Text(
                patientName(a['patientId'].toString()),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${doctorName(a['doctorId'].toString())}\n'
                    '${a['date']} à ${a['heure']}\n'
                    'Motif: ${a['motif']}',
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addAppointment,
        backgroundColor: const Color(0xFF25845A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nouveau rendez-vous'),
      ),
    );
  }
}
