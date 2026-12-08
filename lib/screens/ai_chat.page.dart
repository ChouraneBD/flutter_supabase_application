
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_selector/file_selector.dart';

class AIChatPage extends StatefulWidget {
  const AIChatPage({super.key});

  @override
  State<AIChatPage> createState() => _AIChatPageState();
}

class _AIChatPageState extends State<AIChatPage> {

  final TextEditingController _questionController =
      TextEditingController();

  // Adresse du serveur FastAPI
  final String _baseUrl = 'http://127.0.0.1:8001';

  // Variables du chatbot
  String _answer = '';
  bool _isLoading = false;

  // Liste des sources documentaires
  List<dynamic> _sources = [];

  // Variables pour l'importation du document
  bool _isUploading = false;
  String? _documentId;
  String _fileName = '';
  int _chunks = 0;

  // Analyse visuelle
  bool _visual = false;

  // Délai pour les traitements longs
  static const Duration _timeout =
      Duration(seconds: 3600);


  // ==========================================
  // 1. IMPORTATION DU DOCUMENT PDF OU TXT
  // ==========================================

 
Future<void> uploadDocument() async {
  if (_isUploading || _isLoading) return;

  try {
    // Sélection du document
    const typeGroup = XTypeGroup(
      label: 'Documents PDF et TXT',
      extensions: ['pdf', 'txt'],
      mimeTypes: ['application/pdf', 'text/plain'],
    );

    final file = await openFile(
      acceptedTypeGroups: [typeGroup],
    );

    if (!mounted || file == null) return;

    setState(() {
      _isUploading = true;
      _answer = 'Importation du document en cours...';
      _sources = [];
    });

    final bytes = await file.readAsBytes();

    // Création de la requête HTTP
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$_baseUrl/upload'),
    );

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: file.name,
      ),
    );

    debugPrint('Envoi du fichier : ${file.name}');

    final streamedResponse = await request
        .send()
        .timeout(_timeout);

    final response = await http.Response
        .fromStream(streamedResponse)
        .timeout(_timeout);

    debugPrint('Code HTTP : ${response.statusCode}');
    debugPrint('Réponse : ${response.body}');

    if (!mounted) return;

    if (response.statusCode == 200) {
      final data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      final documentId = data['document_id'];

      if (documentId is! String || documentId.isEmpty) {
        throw Exception('Identifiant du document manquant.');
      }

      setState(() {
        _documentId = documentId;
        _fileName = data['filename'] ?? file.name;
        _chunks = data['chunks'] ?? 0;

        _answer =
            'Document indexé avec succès. '
            'Vous pouvez poser vos questions.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document importé avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      setState(() {
        _answer = getErrorMessage(response);
      });
    }
  } catch (e) {
    debugPrint('Erreur importation : $e');

    if (!mounted) return;

    setState(() {
      _answer = 'Erreur d’importation : $e';
    });
  } finally {
    if (mounted) {
      setState(() {
        _isUploading = false;
      });
    }
  }
}

  // ==========================================
  // 2. ENVOYER UNE QUESTION AU CHATBOT RAG
  // ==========================================

  Future<void> askQuestion() async {

    final question = _questionController.text.trim();

    if (question.isEmpty ||
        _isLoading ||
        _isUploading) {
      return;
    }

    if (_documentId == null) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez importer un document.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _isLoading = true;
      _answer = '';
      _sources = [];
    });

    try {

      final response = await http
          .post(
            Uri.parse('$_baseUrl/chat'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'question': question,
              'document_ids': [_documentId],
              'visual': _visual,
              'page': null,
              'visual_mode': 'auto',
            }),
          )
          .timeout(_timeout);

      if (!mounted) return;

      if (response.statusCode == 200) {

        final data = jsonDecode(
          utf8.decode(response.bodyBytes),
        );

        // Récupération de la réponse et des sources
        setState(() {
          _answer = data['answer']?.toString() ?? '';

          _sources = data['sources'] is List
              ? List<dynamic>.from(data['sources'])
              : [];
        });

      } else {

        setState(() {
          _answer = getErrorMessage(response);
        });

      }

    } catch (e) {

      if (!mounted) return;

      setState(() {
        _answer = 'Erreur de connexion : $e';
      });

    } finally {

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }

    }
  }


  // ==========================================
  // 3. GESTION DES CODES HTTP
  // ==========================================

  String getErrorMessage(http.Response response) {

    String message;

    switch (response.statusCode) {

      case 400:
        message = '400 : Requête incorrecte';
        break;

      case 401:
        message = '401 : Authentification requise';
        break;

      case 404:
        message = '404 : Ressource introuvable';
        break;

      case 405:
        message = '405 : Méthode HTTP non autorisée';
        break;

      case 413:
        message = '413 : Fichier trop volumineux';
        break;

      case 422:
        message = '422 : Données invalides';
        break;

      case 500:
        message = '500 : Erreur interne du serveur';
        break;

      case 502:
        message = '502 : Erreur du service IA (OpenRouter)';
        break;

      default:
        message =
            'Erreur du serveur : ${response.statusCode}';
    }

    // Récupération du détail envoyé par FastAPI
    try {

      final data = jsonDecode(
        utf8.decode(response.bodyBytes),
      );

      if (data['detail'] != null) {
        message += '\n${data['detail']}';
      }

    } catch (_) {
      // Conserver le message HTTP initial
    }

    return message;
  }


  // ==========================================
  // 4. LIBERATION DES RESSOURCES
  // ==========================================

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }


  // ==========================================
  // 5. INTERFACE GRAPHIQUE FLUTTER
  // ==========================================

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text('Chatbot EMSI - OpenRouter'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),

      body: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            // Bouton d'importation du document
            ElevatedButton.icon(

              onPressed: _isUploading || _isLoading
                  ? null
                  : uploadDocument,

              icon: const Icon(Icons.upload_file),

              label: const Text(
                'Importer un document PDF ou TXT',
              ),

            ),

            const SizedBox(height: 10),


            // Chargement pendant l'indexation
            if (_isUploading) ...[

              const LinearProgressIndicator(),

              const SizedBox(height: 10),

              const Text(
                'Importation et indexation du document...',
                style: TextStyle(
                  color: Colors.indigo,
                ),
              ),

            ],


            // Informations du document importé
            if (_documentId != null) ...[

              Card(

                color: Colors.green.shade50,

                child: ListTile(

                  leading: const Icon(
                    Icons.picture_as_pdf,
                    color: Colors.green,
                    size: 35,
                  ),

                  title: Text(_fileName),

                  subtitle: Text(
                    'Document indexé : $_chunks passages',
                  ),

                  trailing: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                  ),

                ),
              ),

            ],

            const SizedBox(height: 15),


            // Activation de l'analyse visuelle
            CheckboxListTile(

              title: const Text(
                'Analyse visuelle',
              ),

              subtitle: const Text(
                'Images, tableaux et infographies',
              ),

              secondary: const Icon(
                Icons.image_search,
                color: Colors.indigo,
              ),

              value: _visual,

              activeColor: Colors.indigo,

              onChanged: _isLoading || _isUploading
                  ? null
                  : (value) {

                      setState(() {
                        _visual = value ?? false;
                      });

                    },

            ),

            const SizedBox(height: 10),


            // Champ de saisie de la question
            TextField(

              controller: _questionController,

              enabled: !_isLoading && !_isUploading,

              decoration: const InputDecoration(

                labelText: 'Posez votre question',

                border: OutlineInputBorder(),

                prefixIcon: Icon(Icons.smart_toy),

              ),

              onSubmitted: (_) {
                askQuestion();
              },

            ),

            const SizedBox(height: 15),


            // Bouton d'envoi
            ElevatedButton.icon(

              onPressed: _isLoading ||
                      _isUploading ||
                      _documentId == null
                  ? null
                  : askQuestion,

              icon: const Icon(Icons.send),

              label: const Text('Send'),

            ),

            const SizedBox(height: 15),


            // Indicateur de chargement
            if (_isLoading) ...[

              const CircularProgressIndicator(),

              const SizedBox(height: 10),

              const Text(
                'Analyse du document en cours...',
              ),

            ],


            // ==================================
            // REPONSE ET SOURCES COMME LE PROF
            // ==================================

            Expanded(

              child: SingleChildScrollView(

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Text(
                      _answer,
                      style: const TextStyle(
                        fontSize: 17,
                      ),
                    ),

                    const SizedBox(height: 20),

                    if (_sources.isNotEmpty) ...[

                      const Divider(),

                      const Text(
                        'Sources consultées :',

                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),

                      ),

                      const SizedBox(height: 10),

                      for (final source in _sources)

                        Padding(

                          padding: const EdgeInsets.only(
                            bottom: 8,
                          ),

                          child: Row(

                            crossAxisAlignment:
                                CrossAxisAlignment.start,

                            children: [

                              const Icon(
                                Icons.description,
                                size: 20,
                                color: Colors.indigo,
                              ),

                              const SizedBox(width: 8),

                              Expanded(

                                child: Text(

                                  source.toString(),

                                  style: const TextStyle(
                                    fontSize: 15,
                                  ),

                                ),
                              ),

                            ],
                          ),
                        ),

                    ],

                  ],
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
