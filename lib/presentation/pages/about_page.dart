import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/firebase_setup.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:material_ui/material_ui.dart';

class AboutPage extends StatelessWidget {
  static const routeName = '/about';

  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: Container(
                  color: kPrussianBlue,
                  child: Center(
                    child: Image.asset('assets/circle-g.png', width: 128),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(32.0),
                  color: kMikadoYellow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Ditonton merupakan sebuah aplikasi katalog film yang dikembangkan oleh Dicoding Indonesia sebagai contoh proyek aplikasi untuk kelas Menjadi Flutter Developer Expert.',
                        style: TextStyle(color: Colors.black87, fontSize: 16),
                        textAlign: TextAlign.justify,
                      ),
                      // Crashlytics hanya aktif di Android (lihat firebase_setup.dart).
                      if (isFirebaseSupported) ...[
                        const SizedBox(height: 24),
                        Center(
                          child: ElevatedButton.icon(
                            key: const Key('test_crash_button'),
                            // Sengaja membuat aplikasi crash supaya laporannya
                            // muncul di Firebase Console > Crashlytics.
                            onPressed: () =>
                                FirebaseCrashlytics.instance.crash(),
                            icon: const Icon(Icons.bug_report),
                            label: const Text('Test Crash'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          SafeArea(
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.arrow_back),
            ),
          ),
        ],
      ),
    );
  }
}
