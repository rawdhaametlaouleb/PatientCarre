import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Patient {
  final String id;
  final String nom;
  final String prenom;
  final String dateNaissance;
  final String telephone;
  final String email;

  Patient({
    this.id = '',
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    required this.telephone,
    required this.email,
  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id']?.toString() ?? '',
      nom: json['nom']?.toString() ?? '',
      prenom: json['prenom']?.toString() ?? '',
      dateNaissance: json['dateNaissance']?.toString() ?? '',
      telephone: json['telephone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nom': nom,
      'prenom': prenom,
      'dateNaissance': dateNaissance,
      'telephone': telephone,
      'email': email,
    };
  }

  String get fullName => '$prenom $nom';
}

class PatientsPage extends StatefulWidget {
  final String token;

  const PatientsPage({
    super.key,
    required this.token,
  });

  @override
  State<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends State<PatientsPage> {
  static const String apiUrl =
      'http://10.0.2.2:8081/api/patients';

  List<Patient> patients = [];
  bool isLoading = true;
  String searchText = '';

  final TextEditingController searchController =
  TextEditingController();

  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer ${widget.token}',
  };

  @override
  void initState() {
    super.initState();
    loadPatients();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // LOAD PATIENTS

  Future<void> loadPatients() async {
    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);

        final result = data.map((item) {
          return Patient.fromJson(
            Map<String, dynamic>.from(item),
          );
        }).toList();

        if (!mounted) return;

        setState(() {
          patients = result;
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

  // ADD OR EDIT PATIENT

  Future<void> showPatientDialog({Patient? patient}) async {
    final nom = TextEditingController(text: patient?.nom ?? '');
    final prenom =
    TextEditingController(text: patient?.prenom ?? '');
    final date =
    TextEditingController(text: patient?.dateNaissance ?? '');
    final telephone =
    TextEditingController(text: patient?.telephone ?? '');
    final email =
    TextEditingController(text: patient?.email ?? '');

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            patient == null
                ? 'Ajouter un patient'
                : 'Modifier le patient',
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _field(nom, 'Nom'),
                  _field(prenom, 'Prénom'),
                  _field(
                    date,
                    'Date de naissance (YYYY-MM-DD)',
                  ),
                  _field(telephone, 'Téléphone'),
                  _field(email, 'Email'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: Text(
                patient == null ? 'Ajouter' : 'Modifier',
              ),
            ),
          ],
        );
      },
    );

    if (result == true) {
      final newPatient = Patient(
        id: patient?.id ?? '',
        nom: nom.text.trim(),
        prenom: prenom.text.trim(),
        dateNaissance: date.text.trim(),
        telephone: telephone.text.trim(),
        email: email.text.trim(),
      );

      await savePatient(
        newPatient,
        isEditing: patient != null,
      );
    }

    nom.dispose();
    prenom.dispose();
    date.dispose();
    telephone.dispose();
    email.dispose();
  }

  Widget _field(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Champ obligatoire';
          }

          if (label.contains('Date') &&
              !RegExp(r'^\d{4}-\d{2}-\d{2}$')
                  .hasMatch(value.trim())) {
            return 'Exemple: 2000-05-15';
          }

          if (label == 'Email' &&
              !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                  .hasMatch(value.trim())) {
            return 'Email invalide';
          }

          return null;
        },
      ),
    );
  }

  // SAVE PATIENT

  Future<void> savePatient(
      Patient patient, {
        required bool isEditing,
      }) async {
    try {
      final url = isEditing
          ? Uri.parse('$apiUrl/${patient.id}')
          : Uri.parse(apiUrl);

      final response = isEditing
          ? await http.put(
        url,
        headers: headers,
        body: jsonEncode(patient.toJson()),
      )
          : await http.post(
        url,
        headers: headers,
        body: jsonEncode(patient.toJson()),
      );

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204) {
        await loadPatients();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Patient modifié avec succès'
                  : 'Patient ajouté avec succès',
            ),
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

  // DELETE PATIENT

  Future<void> deletePatient(Patient patient) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer le patient'),
        content: Text(
          'Voulez-vous supprimer ${patient.fullName} ?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final response = await http.delete(
        Uri.parse('$apiUrl/${patient.id}'),
        headers: headers,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 204) {
        await loadPatients();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Patient supprimé avec succès'),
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

  // BUILD PAGE

  @override
  Widget build(BuildContext context) {
    final filteredPatients = patients.where((patient) {
      return patient.fullName
          .toLowerCase()
          .contains(searchText.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),
      appBar: AppBar(
        title: const Text(
          'Liste des patients',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF245C42),
        actions: [
          IconButton(
            onPressed: loadPatients,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: (value) {
                setState(() => searchText = value);
              },
              decoration: InputDecoration(
                hintText: 'Rechercher un patient...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : filteredPatients.isEmpty
                ? const Center(
              child: Text('Aucun patient trouvé'),
            )
                : RefreshIndicator(
              onRefresh: loadPatients,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                itemCount: filteredPatients.length,
                itemBuilder: (context, index) {
                  final patient =
                  filteredPatients[index];

                  return Card(
                    color: Colors.white,
                    margin: const EdgeInsets.only(
                      bottom: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      contentPadding:
                      const EdgeInsets.all(12),
                      leading: CircleAvatar(
                        backgroundColor:
                        const Color(0xFFE4F3EA),
                        child: Text(
                          patient.fullName.isNotEmpty
                              ? patient.fullName[0]
                              .toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Color(0xFF25845A),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        patient.fullName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${patient.email}\n'
                            '${patient.telephone}\n'
                            'Né(e) le : ${patient.dateNaissance}',
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            showPatientDialog(
                              patient: patient,
                            );
                          } else if (value == 'delete') {
                            deletePatient(patient);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'edit',
                            child: Text('Modifier'),
                          ),
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Supprimer'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showPatientDialog(),
        backgroundColor: const Color(0xFF25845A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter patient'),
      ),
    );
  }
}