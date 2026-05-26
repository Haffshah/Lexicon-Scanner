/// All static string constants used across the app.
/// Never hard-code user-visible strings in widget files — reference them here.
class AppStrings {
  AppStrings._();

  // ─── App Meta ────────────────────────────────────────────────────────────────
  static const String appName        = 'Lexicon Pro Scanner';
  static const String appTagline     = 'Scan. Extract. Connect.';

  // ─── Common Actions ───────────────────────────────────────────────────────────
  static const String ok             = 'OK';
  static const String cancel         = 'Cancel';
  static const String save           = 'Save';
  static const String delete         = 'Delete';
  static const String edit           = 'Edit';
  static const String done           = 'Done';
  static const String retry          = 'Retry';
  static const String close          = 'Close';
  static const String confirm        = 'Confirm';
  static const String yes            = 'Yes';
  static const String no             = 'No';
  static const String back           = 'Back';
  static const String next           = 'Next';
  static const String submit         = 'Submit';
  static const String search         = 'Search';
  static const String share          = 'Share';
  static const String copy           = 'Copy';

  // ─── Scanner Screen ───────────────────────────────────────────────────────────
  static const String scannerTitle           = 'LEXICON PRO';
  static const String scanInstruction        = 'Align card inside frame & shoot';
  static const String capturingFrame         = 'Capturing frame...';
  static const String extractingFields       = 'Extracting fields with Gemini...';
  static const String extractionComplete     = 'Extraction complete';
  static const String noCamera              = 'No camera available on this device';

  // ─── Contact Edit / Save Dialog ───────────────────────────────────────────────
  static const String extractedIntelligence  = 'Extracted Intelligence';
  static const String fullName               = 'Full Name';
  static const String jobTitle               = 'Job Title';
  static const String company               = 'Company';
  static const String emailAddress           = 'Email Address';
  static const String phoneNumber            = 'Phone Number';
  static const String website               = 'Website';
  static const String address               = 'Address';
  static const String notes                 = 'Notes';
  static const String exportToNativeContacts = 'Export to Native Contacts';
  static const String saveInternally         = 'Save Internally';

  // ─── Success Messages ─────────────────────────────────────────────────────────
  static const String contactSavedSuccess    = 'Successfully exported to Address Book!';
  static const String copiedToClipboard      = 'Copied to clipboard';

  // ─── Error Messages ───────────────────────────────────────────────────────────
  static const String errorGeneric           = 'Something went wrong. Please try again.';
  static const String errorNetworkTitle      = 'Network Error';
  static const String errorNetwork           = 'Please check your internet connection.';
  static const String errorContactPermission = 'Contacts permission denied.';
  static const String errorCameraPermission  = 'Camera permission denied.';
  static const String errorFailedToSave      = 'Failed to save contact.';
  static const String errorEmptyResponse     = 'No data extracted from the image.';
  static const String errorServerFailed      = 'Server returned an error. Please try again.';

  // ─── Permissions ─────────────────────────────────────────────────────────────
  static const String permCameraTitle        = 'Camera Permission';
  static const String permCameraDesc         = 'We need camera access to scan business cards.';
  static const String permContactsTitle      = 'Contacts Permission';
  static const String permContactsDesc       = 'We need contacts access to save scanned cards.';
  static const String openSettings          = 'Open Settings';

  // ─── Empty States ─────────────────────────────────────────────────────────────
  static const String emptyContacts          = 'No scanned contacts yet.';
  static const String emptyContactsSubtext   = 'Scan a business card to get started.';

  // ─── Validation ───────────────────────────────────────────────────────────────
  static const String validationRequired     = 'This field is required.';
  static const String validationEmail        = 'Enter a valid email address.';
  static const String validationPhone        = 'Enter a valid phone number.';
}
