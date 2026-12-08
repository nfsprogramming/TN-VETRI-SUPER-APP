import 'package:flutter/material.dart';

class Svc {
  final String id, en, ta, desc;
  final IconData icon;
  final int group; // 0 announced, 1 campaign plan, 2 concept
  final List<String> docs;
  const Svc(this.id, this.en, this.ta, this.icon, this.group, this.desc,
      [this.docs = const ['Identity proof', 'Address proof']]);
  String get name => st.tamil ? ta : en;
}

const svcs = <Svc>[
  Svc('birth', 'Birth certificate', 'பிறப்புச் சான்றிதழ்', Icons.description_outlined, 0, 'Apply for a birth certificate and track it online.', ['Hospital birth record', 'Parent ID proof', 'Address proof']),
  Svc('ration', 'Ration card', 'குடும்ப அட்டை', Icons.badge_outlined, 0, 'Apply for or update your family / ration card.', ['Family photo', 'Address proof', 'Identity proof']),
  Svc('licence', 'Licence renewal', 'உரிமம் புதுப்பித்தல்', Icons.directions_car_outlined, 0, 'Renew your driving licence without a visit.', ['Current licence', 'Passport photo']),
  Svc('land', 'Land records', 'நில ஆவணங்கள்', Icons.map_outlined, 1, 'View and request land records.', ['Survey number', 'Identity proof']),
  Svc('pension', 'Pension', 'ஓய்வூதியம்', Icons.favorite_border, 1, 'Apply for pension schemes.', ['Age proof', 'Bank passbook']),
  Svc('welfare', 'Welfare enrolment', 'நலத்திட்டப் பதிவு', Icons.groups_outlined, 1, 'Enrol in welfare schemes you qualify for.'),
  Svc('citizen', 'Citizen Card', 'குடிமக்கள் அட்டை', Icons.credit_card, 1, 'A household card that matches you to benefits.'),
  Svc('grievance', 'Grievances', 'புகார்கள்', Icons.chat_bubble_outline, 1, 'Register and track a complaint.'),
  Svc('community', 'Community cert.', 'சாதிச் சான்று', Icons.people_outline, 2, 'Request a community certificate.'),
  Svc('income', 'Income cert.', 'வருமானச் சான்று', Icons.receipt_long_outlined, 2, 'Request an income certificate.'),
  Svc('patta', 'Patta / Chitta', 'பட்டா / சிட்டா', Icons.landscape_outlined, 2, 'Get patta and chitta extracts.'),
  Svc('power', 'Electricity bill', 'மின் கட்டணம்', Icons.bolt, 2, 'View and pay your electricity bill.'),
  Svc('water', 'Water bill', 'குடிநீர் கட்டணம்', Icons.water_drop_outlined, 2, 'View and pay your water bill.'),
  Svc('tax', 'Property tax', 'சொத்து வரி', Icons.apartment, 2, 'Pay your property tax.'),
  Svc('edu', 'Education aid', 'கல்வி உதவித்தொகை', Icons.school_outlined, 2, 'Apply for scholarships and education aid.'),
];
Svc svcById(String id) => svcs.firstWhere((s) => s.id == id);
const groupNames = ['Announced', 'Campaign plan', 'Concept'];
const groupSub = ['Assembly, 25 Aug', 'April speech', 'Design suggestions'];

class AppItem {
  final String ref, date;
  final Svc svc;
  int stage; // 0 submitted, 1 in review, 2 approved, 3 ready
  bool draft;
  AppItem(this.ref, this.svc, this.stage, {this.draft = false, this.date = 'Today'});
  String get label => draft ? 'Draft' : const ['Submitted', 'In review', 'Approved', 'Ready'][stage];
  int get kind => draft ? 2 : (stage == 1 ? 1 : (stage == 0 ? 0 : 2));
}

class Notice {
  final String title, sub;
  bool unread;
  Notice(this.title, this.sub, this.unread);
}

class DocItem {
  final String name, sub;
  final bool verified;
  final IconData icon;
  DocItem(this.name, this.sub, this.verified, this.icon);
}

class AppState extends ChangeNotifier {
  bool tamil = false, dark = false, offline = false, push = true, bio = true;
  double scale = 1;
  final apps = <AppItem>[
    AppItem('DEMO-0001', svcs[0], 1),
    AppItem('DEMO-0002', svcs[2], 0),
    AppItem('DEMO-0000', svcs[1], 2, date: '2 Dec'),
    AppItem('DEMO-0003', svcs[3], 0, draft: true, date: 'Yesterday'),
  ];
  final notices = <Notice>[
    Notice('Application in review', 'Birth certificate · officer assigned', true),
    Notice('Document needed', 'Passport photo for licence renewal', true),
    Notice('Scheme match found', 'Old-age pension', false),
    Notice('Ration card approved', '2 Dec', false),
  ];
  final docs = <DocItem>[
    DocItem('Ration card', 'Added 2 Dec', true, Icons.badge_outlined),
    DocItem('Driving licence', 'Added 5 Dec', true, Icons.directions_car_outlined),
    DocItem('Birth record', 'Hospital record', false, Icons.description_outlined),
  ];
  int _n = 3, _g = 0;
  String nextRef() => 'DEMO-${(++_n).toString().padLeft(4, '0')}';
  String nextGrv() => 'GRV-${(++_g).toString().padLeft(4, '0')}';
  int get unread => notices.where((n) => n.unread).length;
  void change(VoidCallback f) {
    f();
    notifyListeners();
  }
}

final st = AppState();
final tabIdx = ValueNotifier<int>(0);

const _ta = {
  'Home': 'முகப்பு', 'Services': 'சேவைகள்', 'Track': 'நிலை', 'Profile': 'சுயவிவரம்',
  'Welcome to\nVetri Tamil Nadu': 'வரவேற்கிறோம்\nவெற்றி தமிழ்நாடு',
  'Access government services with one secure sign-in.': 'அனைத்து அரசு சேவைகளும் ஒரே பாதுகாப்பான உள்நுழைவில்.',
  'Send OTP': 'OTP அனுப்பு', 'Verify': 'சரிபார்', 'Mobile number': 'மொபைல் எண்',
  'Continue': 'தொடர்க', 'Apply now': 'இப்போது விண்ணப்பி', 'Search 500+ services': '500+ சேவைகளைத் தேடுக',
  'Search services': 'சேவைகளைத் தேடுக', 'See all': 'அனைத்தும்', 'Recent activity': 'சமீபத்திய செயல்பாடு',
  'My applications': 'என் விண்ணப்பங்கள்', 'Notifications': 'அறிவிப்புகள்', 'Settings': 'அமைப்புகள்',
  'Language': 'மொழி', 'Dark mode': 'இருண்ட பயன்முறை', 'Text size': 'எழுத்து அளவு', 'Sign out': 'வெளியேறு',
  'Submit application': 'விண்ணப்பத்தைச் சமர்ப்பி', 'Raise a grievance': 'புகார் அளிக்க', 'Citizen Card': 'குடிமக்கள் அட்டை',
  'My documents': 'என் ஆவணங்கள்', 'Announced': 'அறிவிக்கப்பட்டது', 'Campaign plan': 'பிரச்சாரத் திட்டம்',
  'Concept': 'கருத்து', 'In review': 'பரிசீலனையில்', 'Approved': 'அனுமதிக்கப்பட்டது', 'Submitted': 'சமர்ப்பிக்கப்பட்டது',
  'Ready': 'தயார்', 'Draft': 'வரைவு', 'Drafts': 'வரைவுகள்', 'All': 'அனைத்தும்', 'Hello': 'வணக்கம்',
  'No applications yet': 'இன்னும் விண்ணப்பங்கள் இல்லை', "You're offline": 'இணைப்பு இல்லை',
  'Try again': 'மீண்டும் முயல்க', 'Browse services': 'சேவைகளைப் பார்க்க', 'Application submitted': 'விண்ணப்பம் சமர்ப்பிக்கப்பட்டது',
  'Matched schemes': 'பொருந்தும் திட்டங்கள்', 'Your details': 'உங்கள் விவரங்கள்', 'Upload documents': 'ஆவணங்களைப் பதிவேற்றுக',
  'Pay fee': 'கட்டணம் செலுத்து', 'Review & submit': 'சரிபார்த்து சமர்ப்பி', 'Service details': 'சேவை விவரம்',
  'Documents needed': 'தேவையான ஆவணங்கள்', 'Mark all read': 'அனைத்தையும் படித்ததாக்கு', 'Today': 'இன்று', 'Earlier': 'முன்னர்',
  'Help & support': 'உதவி', 'Privacy & security': 'தனியுரிமை', 'Back to home': 'முகப்புக்குத் திரும்பு', 'Track application': 'விண்ணப்பத்தைக் கண்காணி',
  'Submit grievance': 'புகாரைச் சமர்ப்பி', 'Raise a grievance ': 'புகார் பதிவு',
};
String tr(String k) => st.tamil ? (_ta[k] ?? k) : k;
