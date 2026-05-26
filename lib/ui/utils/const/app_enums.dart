/// App-wide enumerations.
/// Add feature-specific enums here to keep them centralized and discoverable.
library;

// ─── UI State ─────────────────────────────────────────────────────────────────
enum LoadingState {
  idle,
  loading,
  success,
  error,
}

// ─── Scanner ──────────────────────────────────────────────────────────────────
enum ScanMode {
  camera,   // Live camera capture
  gallery,  // Pick from gallery
}

enum ScanStatus {
  idle,
  capturing,
  processing,
  complete,
  failed,
}

// ─── Contact Source ───────────────────────────────────────────────────────────
enum ContactSource {
  scanned,    // Added via card scanner
  manual,     // Manually entered by the user
  imported,   // Imported from device contacts
}

// ─── Export Format ────────────────────────────────────────────────────────────
enum ExportFormat {
  vCard,
  csv,
  json,
}

// ─── Sort Order ───────────────────────────────────────────────────────────────
enum SortOrder {
  nameAsc,
  nameDesc,
  dateAddedDesc,
  dateAddedAsc,
  companyAsc,
}

// ─── Permission Status ────────────────────────────────────────────────────────
enum AppPermissionStatus {
  unknown,
  granted,
  denied,
  permanentlyDenied,
}
