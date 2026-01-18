import 'package:flutter/material.dart';
import '../database/database_manager.dart';
import '../modele/redacteur.dart';

class RedacteurInterface extends StatefulWidget {
  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  // Couleur principale (rose comme sur l'image)
  static const Color kPrimary = Color(0xFFE91E63);

  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  final DatabaseManager dbManager = DatabaseManager();
  List<Redacteur> redacteurs = [];

  @override
  void initState() {
    super.initState();
    chargerRedacteurs();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> chargerRedacteurs() async {
    final data = await dbManager.getAllRedacteurs();
    if (!mounted) return;
    setState(() => redacteurs = data);
  }

  Future<void> ajouterRedacteur() async {
    final nom = _nomController.text.trim();
    final prenom = _prenomController.text.trim();
    final email = _emailController.text.trim();

    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs.')),
      );
      return;
    }

    await dbManager.insertRedacteur(
      Redacteur.sansId(nom: nom, prenom: prenom, email: email),
    );

    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();

    await chargerRedacteurs();
  }

  void modifierRedacteur(Redacteur r) {
    final editNomController = TextEditingController(text: r.nom);
    final editPrenomController = TextEditingController(text: r.prenom);
    final editEmailController = TextEditingController(text: r.email);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Modifier le rédacteur'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: editNomController,
                decoration: const InputDecoration(labelText: 'Nom'),
              ),
              TextField(
                controller: editPrenomController,
                decoration: const InputDecoration(labelText: 'Prénom'),
              ),
              TextField(
                controller: editEmailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
            onPressed: () async {
              final nom = editNomController.text.trim();
              final prenom = editPrenomController.text.trim();
              final email = editEmailController.text.trim();

              if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Veuillez remplir tous les champs.')),
                );
                return;
              }

              await dbManager.updateRedacteur(
                Redacteur(
                  id: r.id,
                  nom: nom,
                  prenom: prenom,
                  email: email,
                ),
              );

              Navigator.pop(dialogContext);
              await chargerRedacteurs();
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  void supprimerRedacteur(int id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmation'),
        content: const Text('Voulez-vous vraiment supprimer ce rédacteur ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Non'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary),
            onPressed: () async {
              await dbManager.deleteRedacteur(id);
              Navigator.pop(dialogContext);
              await chargerRedacteurs();
            },
            child: const Text('Oui'),
          ),
        ],
      ),
    );
  }

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black54),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: kPrimary, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(primary: kPrimary),
        appBarTheme: const AppBarTheme(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gestion des rédacteurs'),
          leading: IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {},
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {},
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              TextField(
                controller: _nomController,
                decoration: _decoration('Nom'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _prenomController,
                decoration: _decoration('Prénom'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _emailController,
                decoration: _decoration('Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),

              // Bouton rose plein largeur
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text(
                    'Ajouter un Rédacteur',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  onPressed: ajouterRedacteur,
                ),
              ),

              const SizedBox(height: 14),

              Expanded(
                child: ListView.builder(
                  itemCount: redacteurs.length,
                  itemBuilder: (context, index) {
                    final r = redacteurs[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: ListTile(
                        title: Text(
                          '${r.nom} ${r.prenom}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(r.email),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.black54),
                              onPressed: () => supprimerRedacteur(r.id!),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.black54),
                              onPressed: () => modifierRedacteur(r),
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
      ),
    );
  }
}
