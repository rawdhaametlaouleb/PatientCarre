import 'package:flutter/material.dart';
import 'login_page.dart';
import 'patients_page.dart';
import 'doctor_page.dart';
import 'appointment_page.dart';

void main() {
  runApp(const PatientCareApp());
}

class PatientCareApp extends StatefulWidget {
  const PatientCareApp({super.key});

  @override
  State<PatientCareApp> createState() => _PatientCareAppState();
}

class _PatientCareAppState extends State<PatientCareApp> {
  String? token;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PatientCare',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF25845A),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F8F6),
        fontFamily: 'Roboto',
      ),
      home: token == null
          ? LoginPage(
        onLoginSuccess: (receivedToken) {
          setState(() {
            token = receivedToken;
          });
        },
      )
          : DashboardPage(
        token: token!,
        onLogout: () {
          setState(() {
            token = null;
          });
        },
      ),
    );
  }
}

// ================= DASHBOARD =================

class DashboardPage extends StatelessWidget {
  final String token;
  final VoidCallback onLogout;

  const DashboardPage({
    super.key,
    required this.token,
    required this.onLogout,
  });

  void openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  Widget menuCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                icon,
                color: color,
                size: 30,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF245C42),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  'Ouvrir',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 5),
                Icon(
                  Icons.arrow_forward,
                  color: color,
                  size: 17,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F6),

      // APP BAR
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(
              Icons.local_hospital,
              color: Color(0xFF25845A),
              size: 30,
            ),
            SizedBox(width: 10),
            Text(
              'PatientCare',
              style: TextStyle(
                color: Color(0xFF245C42),
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Déconnexion',
            onPressed: onLogout,
            icon: const Icon(
              Icons.logout,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),

      // BODY
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // WELCOME
              const SizedBox(height: 10),

              const Text(
                'Bonjour 👋',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF245C42),
                ),
              ),

              const SizedBox(height: 7),

              const Text(
                'Bienvenue dans votre espace médical',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 25),

              // GREEN BANNER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF25845A),
                      Color(0xFF176342),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Votre santé,\nnotre priorité',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              height: 1.4,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Gérez les patients et les consultations '
                                'facilement.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10),
                    Icon(
                      Icons.health_and_safety,
                      color: Colors.white,
                      size: 75,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // SECTION TITLE
              const Text(
                'Gestion médicale',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF245C42),
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Choisissez le service que vous souhaitez ouvrir',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 18),

              // MENU GRID
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.88,
                children: [

                  // PATIENTS
                  menuCard(
                    context: context,
                    title: 'Patients',
                    description:
                    'Consulter et gérer la liste des patients',
                    icon: Icons.people_alt_outlined,
                    color: const Color(0xFF25845A),
                    onTap: () {
                      openPage(
                        context,
                        PatientsPage(token: token),
                      );
                    },
                  ),

                  // DOCTORS
                  menuCard(
                    context: context,
                    title: 'Médecins',
                    description:
                    'Consulter et ajouter des médecins',
                    icon: Icons.medical_services_outlined,
                    color: const Color(0xFF3985C7),
                    onTap: () {
                      openPage(
                        context,
                        DoctorPage(token: token),
                      );
                    },
                  ),

                  // APPOINTMENTS
                  menuCard(
                    context: context,
                    title: 'Rendez-vous',
                    description:
                    'Consulter et planifier les rendez-vous',
                    icon: Icons.calendar_month_outlined,
                    color: const Color(0xFF9A70C5),
                    onTap: () {
                      openPage(
                        context,
                        AppointmentPage(token: token),
                      );
                    },
                  ),

                  // ADD PATIENT
                  menuCard(
                    context: context,
                    title: 'Nouveau patient',
                    description:
                    'Ajouter rapidement un nouveau patient',
                    icon: Icons.person_add_alt_1,
                    color: const Color(0xFFE49A36),
                    onTap: () {
                      openPage(
                        context,
                        PatientsPage(token: token),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // FOOTER
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.favorite,
                      color: Color(0xFF25845A),
                      size: 22,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'PatientCare - Gestion médicale',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
