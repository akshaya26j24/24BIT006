import 'package:guardia/models/safety_models.dart';

/// Offline catalog of online safety checklist questions and plain-language guides.
class SafetyCatalog {
  const SafetyCatalog._();

  static const List<ChecklistQuestion> questions = <ChecklistQuestion>[
    // Accounts & Passwords
    ChecklistQuestion(
      id: 'acc_unique_passwords',
      title: 'Use a unique password for every important account',
      category: SafetyCategory.accounts,
      defaultPriority: SafetyPriority.high,
      plainSummary:
          'If one website leaks your password, attackers automatically try the same email and password on your bank, email, and social accounts.',
      example:
          'A food-delivery app suffers a data leak. Because you reused that same password on your primary email, someone logs into your inbox and resets your other accounts.',
      actionSteps: <String>[
        'Start with your primary email, banking, and government accounts.',
        'Replace repeated passwords with a unique 12+ character passphrase.',
        'Use a trusted password manager (or built-in device vault) so you do not have to memorize them.',
      ],
    ),
    ChecklistQuestion(
      id: 'acc_two_factor',
      title: 'Enable two-step verification (2FA) on email and financial apps',
      category: SafetyCategory.accounts,
      defaultPriority: SafetyPriority.high,
      plainSummary:
          'Two-step verification blocks someone from signing in even if they steal or guess your password.',
      example:
          'You enter the wrong link and type your password on a fake page. With an authenticator app or hardware key turned on, the attacker still cannot enter without the second code.',
      actionSteps: <String>[
        'Open Security settings on your main email and financial apps.',
        'Choose an authenticator app or passkey over SMS text codes when available.',
        'Turn on login alerts so you hear about unfamiliar sign-ins immediately.',
      ],
    ),
    ChecklistQuestion(
      id: 'acc_recovery_codes',
      title: 'Save backup recovery codes and verify recovery email/phone',
      category: SafetyCategory.accounts,
      defaultPriority: SafetyPriority.medium,
      plainSummary:
          'If you lose your phone or switch numbers, outdated recovery details can lock you out of your own accounts permanently.',
      example:
          'Your phone breaks while traveling and you still had an old phone number listed as your only recovery option.',
      actionSteps: <String>[
        'Check the recovery phone number and secondary email on your main accounts.',
        'Download or write down your one-time 2FA backup codes.',
        'Store those backup codes offline in a safe place away from your phone.',
      ],
    ),

    // Privacy & Sharing
    ChecklistQuestion(
      id: 'priv_social_visibility',
      title: 'Limit who can see your profile, friend list, and past posts',
      category: SafetyCategory.privacy,
      defaultPriority: SafetyPriority.medium,
      plainSummary:
          'Public personal details make it easy for strangers to impersonate you or guess security questions.',
      example:
          'A public birthday, school name, and pet photo help a scammer answer bank verification questions or clone your profile to message your contacts.',
      actionSteps: <String>[
        'Set profile posts and contact lists to Friends or Only Me.',
        'Hide your birth year, phone number, and email address from public search.',
        'Review who can tag you or message you directly.',
      ],
    ),
    ChecklistQuestion(
      id: 'priv_app_permissions',
      title: 'Audit camera, microphone, location, and contacts permissions',
      category: SafetyCategory.privacy,
      defaultPriority: SafetyPriority.high,
      plainSummary:
          'Many apps ask for broad access they do not need to work, quietly collecting location or contact lists in the background.',
      example:
          'A simple flashlight or photo-filter app requests full access to your contacts and precise location even when closed.',
      actionSteps: <String>[
        'Open your phone Privacy or App Permissions menu.',
        'Change location access to "While Using the App" or "Approximate" for non-map apps.',
        'Remove contacts, camera, and microphone access from apps that do not need them.',
      ],
    ),
    ChecklistQuestion(
      id: 'priv_oversharing_docs',
      title: 'Never post IDs, boarding passes, tickets, or home clues online',
      category: SafetyCategory.privacy,
      defaultPriority: SafetyPriority.low,
      plainSummary:
          'Barcodes, QR codes, and document photos contain booking references, addresses, and ID numbers that anyone can scan.',
      example:
          'Sharing a photo of a concert ticket or boarding pass allows someone else to scan the barcode, read your booking code, or cancel your seat.',
      actionSteps: <String>[
        'Crop or blur barcodes, QR codes, license plates, and house numbers before sharing.',
        'Wait until after a trip to post real-time travel location updates publicly.',
        'Share family photos in private albums rather than public feeds.',
      ],
    ),

    // Devices & Networks
    ChecklistQuestion(
      id: 'dev_screen_lock',
      title: 'Protect every phone and laptop with a strong lock and auto-lock',
      category: SafetyCategory.devices,
      defaultPriority: SafetyPriority.high,
      plainSummary:
          'An unlocked phone gives anyone holding it instant access to your email, verification codes, and saved passwords.',
      example:
          'Leaving a phone on a cafe table with a 4-digit PIN like 1234 or a 5-minute auto-lock lets someone open banking or messaging apps.',
      actionSteps: <String>[
        'Use a 6+ digit PIN or alphanumeric passcode (plus fingerprint/face unlock).',
        'Set auto-lock timeout to 30–60 seconds on mobile and 5 minutes on laptops.',
        'Enable "Find My Device" / remote wipe in case your device is lost or stolen.',
      ],
    ),
    ChecklistQuestion(
      id: 'dev_os_updates',
      title: 'Keep your phone, browser, and apps updated automatically',
      category: SafetyCategory.devices,
      defaultPriority: SafetyPriority.high,
      plainSummary:
          'Security updates patch known flaws that attackers actively target on outdated phones and browsers.',
      example:
          'Dismissing system updates for months leaves a known browser bug unpatched when you open an everyday webpage.',
      actionSteps: <String>[
        'Turn on automatic OS and security updates in device settings.',
        'Check your browser and messaging apps for pending updates weekly.',
        'Uninstall apps you no longer use or that no longer receive updates.',
      ],
    ),
    ChecklistQuestion(
      id: 'dev_public_wifi',
      title: 'Avoid sensitive logins on open public Wi-Fi without extra protection',
      category: SafetyCategory.devices,
      defaultPriority: SafetyPriority.medium,
      plainSummary:
          'Fake or unsecured public hotspots can intercept unencrypted traffic or trick your device into connecting automatically.',
      example:
          'Joining an open "Free_Airport_WiFi" hotspot automatically without checking the network name and entering a bank login.',
      actionSteps: <String>[
        'Switch to mobile data when logging into banking or government portals.',
        'Turn off "Auto-join open networks" in Wi-Fi settings.',
        'Always verify the website shows HTTPS and the exact domain spelling.',
      ],
    ),

    // Rights & Reporting
    ChecklistQuestion(
      id: 'rights_phishing_verify',
      title: 'Know how to verify urgent payment, OTP, or account-lock messages',
      category: SafetyCategory.rights,
      defaultPriority: SafetyPriority.high,
      plainSummary:
          'Scammers create fake urgency ("account suspended in 2 hours") to make you tap a link or read out a one-time code.',
      example:
          'A text claims your parcel or bank account is blocked and asks you to confirm an OTP code on a link.',
      actionSteps: <String>[
        'Never share one-time verification codes (OTPs) with callers or chat support.',
        'Close the message and open the official app or type the website address yourself.',
        'Save screenshots, sender numbers, and URLs if you need to report fraud.',
      ],
    ),
    ChecklistQuestion(
      id: 'rights_data_control',
      title: 'Know your right to review, export, or delete personal data on services',
      category: SafetyCategory.rights,
      defaultPriority: SafetyPriority.medium,
      plainSummary:
          'Most platforms and privacy laws give you the right to ask what data a company holds, withdraw consent, or delete unused accounts.',
      example:
          'An old shopping site keeps sending promotional texts and storing your address even though you stopped using it years ago.',
      actionSteps: <String>[
        'Check account Privacy / Data Controls for "Download your data" and "Delete account".',
        'Opt out of ad personalization and third-party data sharing toggles.',
        'Send a written deletion request to the service privacy contact if self-serve fails.',
      ],
    ),
    ChecklistQuestion(
      id: 'rights_incident_response',
      title: 'Keep official reporting channels and evidence steps ready before an issue',
      category: SafetyCategory.rights,
      defaultPriority: SafetyPriority.medium,
      plainSummary:
          'You have the right to report impersonation, cyber fraud, unauthorized charges, or harassment — acting fast preserves evidence.',
      example:
          'Someone creates a fake social profile using your photo or sends unauthorized transactions from a linked card.',
      actionSteps: <String>[
        'Take dated screenshots and save URLs/transaction IDs before blocking an abuser.',
        'Freeze cards via your bank hotline immediately for unauthorized payments.',
        'Use the platform report flow and your national cybercrime/consumer portal.',
      ],
    ),
  ];

  static const List<GuideTopic> topics = <GuideTopic>[];
}
