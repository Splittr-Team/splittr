// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Split.tr';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get enterEmailToContinue => 'Enter your email to continue';

  @override
  String get email => 'Email';

  @override
  String get emailHintText => 'name@example.com';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get passwordHintText => '••••••••';

  @override
  String get login => 'Login';

  @override
  String get doNotHaveAccount => 'Don\'t have an account?';

  @override
  String get signUpWithEmail => 'Sign up with email';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get google => 'Google';

  @override
  String get apple => 'Apple';

  @override
  String get createAccount => 'Create Account';

  @override
  String get joinUs => 'Join Splittr to start splitting bills easily.';

  @override
  String get fullName => 'Full Name';

  @override
  String get fullNameHintText => 'John Doe';

  @override
  String get signUp => 'Sign Up';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get signIn => 'Sign In';

  @override
  String get signUpSuccess => 'Sign Up Successful';

  @override
  String get guestLogin => 'Login as guest';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get groups => 'Groups';

  @override
  String get groupName => 'Group Name';

  @override
  String get groupDescription => 'Group Description';

  @override
  String get createGroup => 'Create Group';

  @override
  String get joinGroup => 'Join Group';

  @override
  String get activities => 'Activities';

  @override
  String get logout => 'Logout';

  @override
  String get profile => 'Profile';

  @override
  String get enterCode => 'Enter the invite code shared by your friend.';

  @override
  String get groupCode => 'Group Code';

  @override
  String get validGroupCode => 'Please enter a valid group code';

  @override
  String get failedToJoinGroup => 'Failed to join group';

  @override
  String get goToDashboard => 'Go to Dashboard';

  @override
  String get joiningGroup => 'Joining group...';

  @override
  String get joiningGroupSubtitle =>
      'Please wait while we add you to the group.';

  @override
  String get inviteCode => 'Invite Code';

  @override
  String get inviteLink => 'Invite Link';

  @override
  String get copyCode => 'Copy Code';

  @override
  String get copyLink => 'Copy Link';

  @override
  String get inviteCodeCopied => 'Invite code copied to clipboard!';

  @override
  String get inviteLinkCopied => 'Invite link copied to clipboard!';

  @override
  String get noGroupsYet => 'No groups yet';

  @override
  String get createGroupEmptyStateSubtitle =>
      'Create a group to start splitting expenses with your friends.';

  @override
  String get youAreOwed => 'You are owed';

  @override
  String get youOwe => 'You owe';

  @override
  String get settleUp => 'Settle up';

  @override
  String get navigationError => 'Navigation Error';

  @override
  String get backToDashboard => 'Back to Dashboard';

  @override
  String get myGroups => 'My Groups';

  @override
  String get groupDetails => 'Group Details';

  @override
  String get deleteGroup => 'Delete Group';

  @override
  String get deleteGroupConfirmation =>
      'Are you sure you want to delete this group? This action cannot be undone.';

  @override
  String get delete => 'Delete';

  @override
  String get failedToLoadPreview => 'Failed to load group preview.';

  @override
  String get close => 'Close';

  @override
  String invitedBy(String creatorName) {
    return 'Invited by $creatorName';
  }

  @override
  String membersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get decline => 'Decline';

  @override
  String get acceptInvite => 'Accept Invite';

  @override
  String get friends => 'Friends';

  @override
  String get myFriends => 'My Friends';

  @override
  String get noFriendsYet => 'No friends yet';

  @override
  String get addFriendsEmptyStateSubtitle =>
      'Add friends to start splitting expenses with them.';

  @override
  String get cancel => 'Cancel';

  @override
  String get activity => 'Activity';

  @override
  String get noRecentActivity => 'No recent activity';

  @override
  String get noRecentActivitySubtitle =>
      'Activities in your groups will appear here.';

  @override
  String get failedToLoadActivities => 'Failed to load activities';

  @override
  String get splitHistory => 'Split History';

  @override
  String get guestMode => 'Guest Mode';

  @override
  String get failedToLoadHistory => 'Failed to load history';

  @override
  String get noPreviousSplits => 'No previous splits';

  @override
  String get createFirstSplitSubtitle =>
      'Create your first split calculation to get started!';

  @override
  String get createYourFirstSplit => 'Create Your First Split';

  @override
  String get newSplit => 'New Split';

  @override
  String get splitsHistoryEmptyStateSubtitle =>
      'Your splits history will show up here once you save them.';

  @override
  String get addFriend => 'Add Friend';

  @override
  String get emailOrPhone => 'Email or Phone Number';

  @override
  String get submit => 'Submit';

  @override
  String get friendAddedSuccessfully => 'Friend added successfully!';

  @override
  String get failedToAddFriend => 'Failed to add friend';

  @override
  String get pleaseEnterEmailOrPhone => 'Please enter email or phone number';

  @override
  String get enterEmailOrPhone => 'Enter email or phone number';

  @override
  String get addMembers => 'Add Members';

  @override
  String get sendInvites => 'Send Invites';

  @override
  String get noFriendsFound => 'No friends found';

  @override
  String get invitesSentSuccessfully => 'Invites sent successfully!';

  @override
  String get leaveOrRemoveGroup => 'Leave Group';

  @override
  String get leaveOrRemoveGroupConfirmation =>
      'Are you sure you want to leave this group? You will not be able to see its expenses.';

  @override
  String get confirm => 'Confirm';

  @override
  String get groupDeletedSuccessfully => 'Group deleted successfully!';

  @override
  String get groupLeftSuccessfully => 'Group left successfully!';

  @override
  String get shareInviteLink => 'Share Invite Link';

  @override
  String get groupSettings => 'Group Settings';

  @override
  String get individualShares => 'Individual Shares';

  @override
  String get noNotificationsYet => 'No notifications yet!';

  @override
  String get retry => 'Retry';

  @override
  String get noMembersFound => 'No members found';

  @override
  String get dangerZone => 'DANGER ZONE';

  @override
  String get profileUpdatedSuccessfully => 'Profile updated successfully';

  @override
  String get user => 'User';

  @override
  String get profileDetails => 'Profile Details';

  @override
  String get preferences => 'Preferences';

  @override
  String get editDetails => 'Edit details';

  @override
  String get emailAddress => 'Email Address';

  @override
  String get defaultCurrency => 'Default Currency';

  @override
  String get enterYourFullName => 'Enter your full name';

  @override
  String get currencyHintText => 'e.g. USD, EUR, INR';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get autoAcceptFriendRequests => 'Auto-Accept Friend Requests';

  @override
  String get autoAcceptFriendRequestsSubtitle =>
      'Automatically approve incoming friend requests';

  @override
  String get expensesWillAppearHere => 'Expenses will appear here';

  @override
  String get groupIconUpdatedSuccessfully => 'Group icon updated successfully';

  @override
  String get changeGroupIcon => 'Change Group Icon';

  @override
  String get changePhoto => 'Change Photo';

  @override
  String get takePhoto => 'Take Photo';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String mediaPermissionDenied(String permission) {
    return 'Permission denied: $permission access';
  }

  @override
  String mediaPickerError(String message) {
    return 'Media picker error: $message';
  }

  @override
  String get socialSignInComingSoon => 'Social sign-in is coming soon.';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get forgotPasswordTitle => 'Reset Password';

  @override
  String get forgotPasswordDescription =>
      'Password reset is currently unavailable. Please contact support or check back in a future update.';

  @override
  String get ok => 'OK';

  @override
  String get editGroup => 'Edit Group';

  @override
  String get save => 'Save';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get groupUpdatedSuccessfully => 'Group updated successfully!';

  @override
  String get friendDetails => 'Friend Details';

  @override
  String get noExpensesYet => 'No expenses yet';

  @override
  String get noExpensesGroupSubtitle =>
      'Add an expense to start splitting with your group.';

  @override
  String get noExpensesFriendSubtitle =>
      'Add an expense to start splitting with this friend.';

  @override
  String get allSettledUp => 'All settled up';

  @override
  String get expenses => 'Expenses';

  @override
  String get owesYou => 'owes you';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get orWithEmail => 'or continue with email';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String verifyEmailSubtitle(String email) {
    return 'We sent a verification link to $email. Please verify your account to continue.';
  }

  @override
  String get checkVerificationButton => 'I\'ve Verified My Email';

  @override
  String get resendVerificationButton => 'Resend Verification Link';

  @override
  String resendCooldown(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get verificationSentSnackbar =>
      'Verification email sent. Please check your inbox.';

  @override
  String get emailNotVerifiedYet =>
      'Email not verified yet. Please check your inbox and click the verification link.';
}
