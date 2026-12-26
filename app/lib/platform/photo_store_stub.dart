import '../storage/photo_store.dart';

PhotoStore createPlatformPhotoStore() => MemoryPhotoStore();
