/// Royalty-free Unsplash photos used by the mock data layer.
///
/// These are placeholders: swap them for your own photography. Every image
/// widget falls back to a designed placeholder if a URL fails to load.
abstract final class MockImages {
  static String _u(String id, {int w = 900}) =>
      'https://images.unsplash.com/$id?w=$w&auto=format&fit=crop&q=80';

  // Dishes
  static final String tajine = _u('photo-1547592180-85f173990554');
  static final String couscous = _u('photo-1512621776951-a57141e9f0e0');
  static final String pastilla = _u('photo-1515003197210-e0cd7184f8b5');
  static final String soup = _u('photo-1547592166-23ac45744acd');
  static final String plate = _u('photo-1504674900247-0877df9cc836');
  static final String salad = _u('photo-1540189549336-e6e99c3679fe');
  static final String saladBowl = _u('photo-1546069901-ba9599a7e63c');
  static final String rice = _u('photo-1512058564366-18510be2db19');
  static final String skewers = _u('photo-1555939594-58d7cb561ad1');
  static final String pancakes = _u('photo-1567620905732-2d1ec7ab7445');
  static final String toast = _u('photo-1482049016688-2d3e1b311543');
  static final String table = _u('photo-1476224203421-9ac39bcb3327');
  static final String dessert = _u('photo-1565958011703-44f9829ba187');
  static final String drink = _u('photo-1544145945-f90425340c7e');

  // Cooks
  static String portrait(String id) => _u(id, w: 400);
  static final List<String> portraits = <String>[
    portrait('photo-1551836022-d5d88e9218df'),
    portrait('photo-1580489944761-15a19d654956'),
    portrait('photo-1534528741775-53994a69daeb'),
    portrait('photo-1494790108377-be9c29b29330'),
    portrait('photo-1438761681033-6461ffad8d80'),
    portrait('photo-1544005313-94ddf0286df2'),
    portrait('photo-1573496359142-b8d87734a5a2'),
    portrait('photo-1487412720507-e7ab37603c6f'),
    portrait('photo-1531123897727-8f129e1688ce'),
    portrait('photo-1607746882042-944635dfe10e'),
    portrait('photo-1500648767791-00dcc994a43e'),
    portrait('photo-1507003211169-0a1dd7228f2d'),
  ];

  // Kitchens
  static final List<String> kitchens = <String>[
    _u('photo-1556909114-f6e7ad7d3136'),
    _u('photo-1556911220-bff31c812dba'),
    _u('photo-1507048331197-7d4ac70811cf'),
  ];
}
