class GalleryResponse {
  final List<String> files;
  final String folder;

  GalleryResponse({
    required this.files,
    required this.folder,
  });

  factory GalleryResponse.fromJson(Map<String, dynamic> json) {
    return GalleryResponse(
      files: (json['files'] as List<dynamic>).cast<String>(),
      folder: json['folder'] ?? '',
    );
  }

  // Helper method to get the full file path
  String getFullFilePath(String fileName) {
    // Construct the full path based on the folder and file name
    // Assuming the base URL is the same as in ApiConstants
    return 'http://3.108.144.206:5009/uploads/get-image/${folder}/$fileName';
  }
}
