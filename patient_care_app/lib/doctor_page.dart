import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Doctor {
  final String id;
  final String nom;
  final String prenom;
  final String specialite;
  final String telephone;
  final String email;

  Doctor({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.specialite,
    required this.telephone,
    required this.email,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id']?.toString() ?? '',
      nom: json['nom']?.toString() ?? '',
      prenom: json['prenom']?.toString() ?? '',
      specialite: json['specialite']?.toString() ?? '',
      telephone: json['telephone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}

class DoctorPage extends StatefulWidget {
  final String token;

  const DoctorPage({super.key, required this.token});

  @override
  State<DoctorPage> createState() => _DoctorPageState();
}

class _DoctorPageState extends State<DoctorPage> {
  final String apiUrl = 'http://10.0.2.2:8081/api/doctors';

  List<Doctor> doctors = [];
  bool isLoading = true;

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ${widget.token}',
  };

  @override
  void initState() {
    super.initState();
    loadDoctors();
  }

  Future<void> loadDoctors() async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        if (!mounted) return;
        setState(() {
          doctors = data.map((item) =>
              Doctor.fromJson(Map<String, dynamic>.from(item))).toList();
          isLoading = false;
        });
      } else {
        throw Exception('Erreur ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Future<void> addDoctor() async {
    final nom = TextEditingController();
    final prenom = TextEditingController();
    final specialite = TextEditingController();
    final telephone = TextEditingController();
    final email = TextEditingController();

    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un médecin'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final field in [
                  [nom, 'Nom'],
                  [prenom, 'Prénom'],
                  [specialite, 'Spécialité'],
                  [telephone, 'Téléphone'],
                  [email, 'Email'],
                ])
                  TextFormField(
                    controller: field[0] as TextEditingController,
                    decoration: InputDecoration(labelText: field[1] as String),
                    validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Champ obligatoire'
                        : null,
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await http.post(
          Uri.parse(apiUrl),
          headers: headers,
          body: jsonEncode({
            'nom': nom.text.trim(),
            'prenom': prenom.text.trim(),
            'specialite': specialite.text.trim(),
            'telephone': telephone.text.trim(),
            'email': email.text.trim(),
          }),
        );

        if (response.statusCode == 200 ||
            response.statusCode == 201) {
          await loadDoctors();
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Médecin ajouté avec succès')),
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

    nom.dispose();
    prenom.dispose();
    specialite.dispose();
    telephone.dispose();
    email.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des médecins'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: loadDoctors,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : doctors.isEmpty
          ? const Center(child: Text('Aucun médecin trouvé'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: doctors.length,
        itemBuilder: (context, index) {
          final doctor = doctors[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.medical_services),
              ),
              title: Text('${doctor.prenom} ${doctor.nom}'),
              subtitle: Text(
                '${doctor.specialite}\n${doctor.telephone}\n${doctor.email}',
              ),
              isThreeLine: true,
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addDoctor,
        child: const Icon(Icons.add),
      ),
    );
  }
}
