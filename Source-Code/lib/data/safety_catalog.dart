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

  static const List<GuideTopic> topics = <GuideTopic>[
    GuideTopic(
      id: 'guide_data_rights',
      title: 'Your Right to Access, Correct & Delete Personal Data',
      category: SafetyCategory.rights,
      summary:
          'You do not have to leave your personal information on apps and websites forever. Most privacy frameworks protect your right to know what is collected, fix mistakes, withdraw consent, and request deletion.',
      keyPoints: <String>[
        'Right to know: You can ask what personal details an app stores and why.',
        'Right to correct: Outdated or inaccurate profile/contact records can be updated.',
        'Right to delete & withdraw consent: Closing unused accounts shrinks your exposure to future leaks.',
        'Right to opt out: You can turn off personalized tracking and marketing messages.',
      ],
      example:
          'You notice an old e-commerce app still sends promotional messages and holds your saved home address. Opening Privacy Settings or emailing their privacy contact lets you request full account erasure.',
      practicalSteps: <String>[
        'Open the app or website Privacy & Data section and download a copy of your data if needed.',
        'Turn off optional ad personalization and third-party sharing toggles.',
        'Use "Delete Account" (not just uninstalling the app) for services you no longer use.',
        'Keep confirmation emails or ticket numbers if you submit a formal deletion request.',
      ],
    ),
    GuideTopic(
      id: 'guide_phishing_otps',
      title: 'Spotting Fake Urgency, Phishing Links & OTP Scams',
      category: SafetyCategory.rights,
      summary:
          'Most online scams rely on panic or excitement rather than technical hacking. Knowing the warning signs protects your money and accounts before you tap.',
      keyPoints: <String>[
        'Legitimate banks, couriers, and support staff NEVER ask for your OTP or PIN.',
        'Artificial deadlines ("blocked in 2 hours") are designed to stop you from thinking.',
        'Look-alike web addresses (e.g., paypa1-verify.com) hide behind friendly display names.',
      ],
      example:
          'You receive an SMS stating "Your bank KYC expired today, tap here to avoid freeze." Opening your official banking app directly shows your account is completely normal.',
      practicalSteps: <String>[
        'Pause whenever a message demands immediate payment, gift cards, or an OTP.',
        'Ignore links in unexpected messages; open the official app or type the trusted URL yourself.',
        'Verify unusual requests from a friend or boss by calling them on a known number.',
        'Report phishing texts/emails inside the app and block the sender.',
      ],
    ),
    GuideTopic(
      id: 'guide_breach_response',
      title: 'First 5 Steps After an Account Hack or Impersonation',
      category: SafetyCategory.rights,
      summary:
          'If an account is taken over, someone impersonates you, or unauthorized charges appear, acting in the right order stops further loss and preserves evidence.',
      keyPoints: <String>[
        'Secure your primary email first — it controls password resets for almost everything else.',
        'Save screenshots, profile URLs, and transaction IDs BEFORE blocking or reporting.',
        'Revoke unknown active sessions and connected third-party apps.',
      ],
      example:
          'Friends tell you an unfamiliar profile using your name and photo is asking them for urgent money transfers.',
      practicalSteps: <String>[
        'Take clear screenshots showing the fake profile URL, messages, and timestamps.',
        'Change passwords on your primary email and affected accounts using a clean device.',
        'Sign out all active devices in security settings and enable app-based 2FA.',
        'Warn close contacts, freeze affected payment cards, and file a platform & cybercrime report.',
      ],
    ),
    GuideTopic(
      id: 'guide_passphrases',
      title: 'Why Unique Passphrases Beat Clever Variations',
      category: SafetyCategory.accounts,
      summary:
          'Changing one number or symbol at the end of the same password does not protect you when automated tools test leaked credentials across thousands of sites.',
      keyPoints: <String>[
        'Length beats complexity: 4 unrelated words ("river-cactus-lamp-orbit") are easy to remember and hard to crack.',
        'Never reuse your email or banking password on forums, shopping, or trial sites.',
        'A password manager fills passwords only on the real website domain, helping catch fake login pages.',
      ],
      example:
          'Instead of using "Akshaya@2024" everywhere, you keep one strong master passphrase for your password vault and generate unique 16-character passwords for every site.',
      practicalSteps: <String>[
        'Audit your top 5 critical accounts: primary email, banking, phone carrier, social, and cloud storage.',
        'Give each of them a completely unique passphrase.',
        'Turn on breach alerts in your browser or password manager.',
      ],
    ),
    GuideTopic(
      id: 'guide_two_factor',
      title: 'Two-Step Verification (2FA) & Safe Backup Codes',
      category: SafetyCategory.accounts,
      summary:
          'Even the strongest password can be phished. Adding a second verification step ensures a stolen password alone is useless — as long as you also save recovery codes.',
      keyPoints: <String>[
        'Authenticator apps and passkeys are much safer than SMS text codes.',
        'Backup codes prevent accidental lockout if your phone is lost, broken, or wiped.',
        'Review recovery phone numbers and secondary emails once every few months.',
      ],
      example:
          'After upgrading your phone, you restore your authenticator or use a printed backup code instead of losing access to your main email.',
      practicalSteps: <String>[
        'Enable app-based 2FA or passkeys on email, banking, and social accounts.',
        'Generate one-time backup codes and store them offline (not in unencrypted public cloud notes).',
        'Remove old phone numbers or former work emails from recovery settings.',
      ],
    ),
    GuideTopic(
      id: 'guide_social_privacy',
      title: 'Locking Down Social Profiles & Avoiding Oversharing',
      category: SafetyCategory.privacy,
      summary:
          'Small details shared casually over time can be combined by strangers to impersonate you, locate your home, or answer security questions.',
      keyPoints: <String>[
        'Keep friend/follower lists private so scammers cannot message your family pretending to be you.',
        'Never post boarding passes, event QR codes, ID cards, or keys online.',
        'Review old public posts and who is allowed to tag you without approval.',
      ],
      example:
          'A photo of a new house key or a parcel shipping label reveals your home address and lock pattern to anyone online.',
      practicalSteps: <String>[
        'Set profile visibility to Friends/Private and hide phone/email lookup.',
        'Enable "Review tags before they appear on your profile".',
        'Blur barcodes, license plates, and address labels before posting photos.',
      ],
    ),
    GuideTopic(
      id: 'guide_app_permissions',
      title: 'Controlling Phone Permissions (Location, Mic, Contacts)',
      category: SafetyCategory.privacy,
      summary:
          'You stay in control of what sensors and personal lists each mobile app can read. Grant only what a feature genuinely needs at the moment you use it.',
      keyPoints: <String>[
        'Prefer "While Using the App" or "Ask Every Time" instead of "Allow all the time".',
        'Use "Approximate Location" for weather, shopping, or news apps.',
        'Denying Contacts access does not stop normal messaging or utility apps from working.',
      ],
      example:
          'A shopping app asks for background location and full contacts access; switching location to "While Using" and denying Contacts keeps the app working privately.',
      practicalSteps: <String>[
        'Open Settings -> Privacy / Permission Manager on Android or iOS.',
        'Review Location, Camera, Microphone, and Contacts one by one.',
        'Uninstall unused apps so they stop running or collecting data.',
      ],
    ),
    GuideTopic(
      id: 'guide_devices_wifi',
      title: 'Device Locks, Automatic Updates & Safer Public Wi-Fi',
      category: SafetyCategory.devices,
      summary:
          'Physical device theft, unpatched software bugs, and fake public hotspots are common everyday risks that simple device defaults prevent.',
      keyPoints: <String>[
        'A 6+ digit PIN or passphrase plus a 30–60s auto-lock protects unlocked sessions.',
        'OS and browser updates fix real security holes attackers actively exploit.',
        'Mobile data is safer than open cafe or airport Wi-Fi for banking and logins.',
      ],
      example:
          'In a coffee shop, you turn off Wi-Fi auto-join and use mobile data to check your bank balance, avoiding an unencrypted look-alike hotspot.',
      practicalSteps: <String>[
        'Set a 6+ digit PIN/passcode, short auto-lock, and Find My Device.',
        'Turn on automatic OS, browser, and app updates.',
        'Disable "Auto-connect to open Wi-Fi" and forget public networks after use.',
      ],
    ),
  ];
}
