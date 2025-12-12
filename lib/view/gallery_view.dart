import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:scholas/model/gallery/gallery_response.dart';
import 'package:scholas/model/student/student_response.dart';
import 'package:scholas/res/secure_storage.dart';
import 'package:scholas/utils/animation_utils.dart';
import 'package:scholas/viewModel/gallery_view_model.dart';

class GalleryView extends StatefulWidget {
  const GalleryView({super.key});

  @override
  GalleryState createState() => GalleryState();
}

class GalleryState extends State<GalleryView> with SingleTickerProviderStateMixin {
  final List<String> sectionTitles = ["Events", "Class", "Notifications"];
  bool _isSpinnerInitialized = false;
  late GalleryViewModel galleryViewModel;

  @override
  void initState() {
    super.initState();

    // Initialize the view model
    galleryViewModel = Provider.of<GalleryViewModel>(context, listen: false);
    final SecureStorage secureStorage = SecureStorage();

    WidgetsBinding.instance.addPostFrameCallback((t) async {
      await galleryViewModel.getStudentList();
      if (galleryViewModel.studentsList.isNotEmpty) {
        final id = await secureStorage.readInt('selected_student_id');
        if (id != null && galleryViewModel.studentsList.isNotEmpty) {
          final matchedStudent = galleryViewModel.studentsList.firstWhere(
                (student) => student.studentId == id,
            orElse: () => galleryViewModel.studentsList[0],
          );

          await galleryViewModel.setSelectedStudentWithoutFetch(
              galleryViewModel.studentsList.firstWhere((s) => s.studentId == matchedStudent.studentId)
          );
          // Load all folders
          await galleryViewModel.loadAllFolders();
        } else {
          await galleryViewModel.setSelectedStudentWithoutFetch(galleryViewModel.studentsList[0]);
          // Load all folders
          await galleryViewModel.loadAllFolders();
        }
      }
    });
  }


  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<GalleryViewModel>(
        builder: (context, model, _) {
          return Column(
            children: [
              Stack(
                children: [
                  // Background SVG
                  SizedBox(
                    width: double.infinity,
                    height: 150,
                    child: SvgPicture.asset(
                      'assets/toolbarbg.svg',
                      fit: BoxFit.fill,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30), // space for status bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.arrow_back,
                                    color: Colors.white,
                                  ),
                                  onPressed: () => Navigator.pop(context),
                                ),
                                const Text(
                                  'Gallery',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            // Student dropdown
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color: Colors.white,
                              ),
                              child: DropdownButton<StudentList>(
                                value: model.selectedStudent,
                                underline: const SizedBox(),
                                isDense: true,
                                items: model.studentsList.map((item) {
                                  return DropdownMenuItem<StudentList>(
                                    value: item,
                                    child: Text(
                                      "${item.studentFirstName} (${item.className.toString().replaceAll("Class", "")}-${item.sectionName})",
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (!_isSpinnerInitialized) {
                                    _isSpinnerInitialized = true;
                                    return; // Ignore first trigger
                                  }

                                  if (val != null && model.selectedStudent != null &&
                                      val.studentId != model.selectedStudent!.studentId) {
                                    model.setSelectedStudent(val);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Removed TabBar
                    ],
                  ),
                ],
              ),
              // Gallery content
              Expanded(
                child: model.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _buildGallerySections(model),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGallerySections(GalleryViewModel model) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        for (int i = 0; i < model.folders.length; i++)
          _buildGallerySection(
            model.folders[i],
            model.galleryResponses[model.folders[i]],
            isFirst: i == 0,
            isLast: i == model.folders.length - 1,
          ),
      ],
    );
  }

  Widget _buildGallerySection(
      String folder,
      GalleryResponse? galleryResponse, {
        bool isFirst = false,
        bool isLast = false,
      }) {
    final String title = folder[0].toUpperCase() + folder.substring(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title with minimal padding
        Padding(
          padding: EdgeInsets.fromLTRB(16.0, isFirst ? 0.0 : 16.0, 16.0, 8.0),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Content
        if (galleryResponse == null || galleryResponse.files.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Center(child: Text('No images found')),
          )
        else
          _buildGalleryGrid(galleryResponse),

        // Bottom spacing (between sections only)
        if (!isLast) const SizedBox(height: 8), // Reduced spacing between sections
      ],
    );
  }

  Widget _buildGalleryGrid(GalleryResponse galleryResponse) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0), // Match title padding
      child: AnimationLimiter(
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 4, // Reduced spacing between grid items
            mainAxisSpacing: 4, // Reduced spacing between grid items
            childAspectRatio: 1.0,
          ),
          itemCount: galleryResponse.files.length,
          itemBuilder: (context, index) {
            final fileName = galleryResponse.files[index];
            final filePath = galleryResponse.getFullFilePath(fileName);
            return AnimationConfiguration.staggeredGrid(
              position: index,
              duration: const Duration(milliseconds: 500),
              columnCount: 2,
              child: SlideAnimation(
                verticalOffset: 50.0,
                child: FadeInAnimation(
                  child: _buildGalleryItem(fileName, filePath),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildGalleryItem(String fileName, String filePath) {
    return GestureDetector(
      onTap: () => _showFullImageGallery(context, fileName, filePath),
      child: AnimationUtils.pulse(
        Card(
          elevation: 2, // Reduced elevation
          margin: EdgeInsets.zero, // Remove card margin
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)), // Smaller radius
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6), // Matching radius
              image: DecorationImage(
                image: NetworkImage(filePath),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        duration: const Duration(milliseconds: 1500),
      ),
    );
  }

  void _showFullImageGallery(BuildContext context, String selectedFileName, String selectedFilePath) {
    // Find the folder this image belongs to
    String? currentFolder;
    List<String> allFiles = [];
    int initialIndex = 0;
    List<String> allFilePaths = [];

    for (var folder in galleryViewModel.folders) {
      final response = galleryViewModel.galleryResponses[folder];
      if (response != null && response.files.contains(selectedFileName)) {
        currentFolder = folder;
        allFiles = response.files;
        initialIndex = allFiles.indexOf(selectedFileName);
        allFilePaths = allFiles.map((file) => response.getFullFilePath(file)).toList();
        break;
      }
    }

    if (currentFolder == null) return;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: EdgeInsets.zero, // Full screen dialog
        child: Scaffold(
          appBar: AppBar(
            title: Text('Gallery'),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: PageController(initialPage: initialIndex),
                  itemCount: allFiles.length,
                  itemBuilder: (context, index) {
                    return AnimationUtils.fadeIn(
                      InteractiveViewer(
                        minScale: 0.5,
                        maxScale: 4.0,
                        child: Center(
                          child: Hero(
                            tag: 'gallery_image_${allFilePaths[index]}',
                            child: Image.network(
                              allFilePaths[index],
                              fit: BoxFit.contain,
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Center(
                                  child: CircularProgressIndicator(
                                    value: loadingProgress.expectedTotalBytes != null
                                        ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                        : null,
                                  ),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.broken_image, size: 64, color: Colors.grey),
                                      SizedBox(height: 16),
                                      Text('Failed to load image', style: TextStyle(color: Colors.grey)),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                      duration: const Duration(milliseconds: 300),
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
