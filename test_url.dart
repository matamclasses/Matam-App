void main() {
  String url = 'https://youtu.be/ZSva9tVuNqQ?si=RG1rulTjNeFfsJCb';
  
  String? _extractVideoId(String url) {
    if (url.isEmpty) return null;
    
    // Handle youtu.be/ID?si=... format
    if (url.contains('youtu.be/')) {
      final parts = url.split('youtu.be/');
      if (parts.length > 1) {
        String idPart = parts[1];
        if (idPart.contains('?')) idPart = idPart.split('?')[0];
        if (idPart.contains('&')) idPart = idPart.split('&')[0];
        return idPart.trim();
      }
    }
    
    // Handle youtube.com/watch?v=ID format
    if (url.contains('v=')) {
      final parts = url.split('v=');
      if (parts.length > 1) {
        String idPart = parts[1];
        if (idPart.contains('&')) idPart = idPart.split('&')[0];
        return idPart.trim();
      }
    }

    return "fallback";
  }
  
  print("Extracted ID: " + (_extractVideoId(url) ?? 'null'));
}
