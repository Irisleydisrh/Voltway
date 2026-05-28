import 'dart:io';

void main() async {
  final libDir = Directory('lib');
  
  final replacements = {
    'AuthBloc': 'AuthViewModel',
    'ProfileBloc': 'ProfileViewModel',
    'WelcomePage': 'WelcomeView',
    'WelcomeView': 'WelcomeView', // Just in case
    'LoginScreen': 'LoginView',
    'LoginView': 'LoginView',
    'login_screen.dart': 'login_view.dart',
    'welcome_page.dart': 'welcome_view.dart',
  };

  void processFiles(Directory dir) {
    if (!dir.existsSync()) return;
    for (var entity in dir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        String content = entity.readAsStringSync();
        String originalContent = content;
        
        replacements.forEach((key, value) {
          content = content.replaceAll(key, value);
        });

        if (content != originalContent) {
          entity.writeAsStringSync(content);
          // print('Updated ${entity.path}');
        }
      }
    }
  }

  processFiles(libDir);
  print('Global rename completed.');
}
