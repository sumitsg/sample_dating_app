// ─── Models ───────────────────────────────────────────────────────────────────

class UserProfile {
  final String id;
  final String name;
  final int age;
  final String title;
  final String company;
  final String location;
  final String bio;
  final String avatarUrl;
  final List<String> interests;
  final String education;
  final bool isVerified;
  final bool isOnline;
  final int compatibilityScore;

  const UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.title,
    required this.company,
    required this.location,
    required this.bio,
    required this.avatarUrl,
    required this.interests,
    required this.education,
    this.isVerified = false,
    this.isOnline = false,
    this.compatibilityScore = 0,
  });
}

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.isRead = false,
  });
}

class Conversation {
  final String id;
  final UserProfile user;
  final ChatMessage lastMessage;
  final int unreadCount;

  const Conversation({
    required this.id,
    required this.user,
    required this.lastMessage,
    this.unreadCount = 0,
  });
}

// ─── Dummy Data ────────────────────────────────────────────────────────────────

const _avatarBase = 'https://i.pravatar.cc/400?img=';

class DummyData {
  static const currentUser = UserProfile(
    id: 'me',
    name: 'Arjun Mehta',
    age: 28,
    title: 'Data Scientist',
    company: 'NeoSOFT Technologies',
    location: 'Mumbai, India',
    bio: 'Building intelligent systems by day, exploring Mumbai\'s food scene by night. Avid chess player and occasional trekker. Looking for someone equally driven and curious.',
    avatarUrl: '${_avatarBase}11',
    interests: ['Chess', 'Machine Learning', 'Trekking', 'Food', 'Books'],
    education: 'IIT Bombay — B.Tech CS',
    isVerified: true,
    isOnline: true,
    compatibilityScore: 0,
  );

  static const List<UserProfile> dailyMatches = [
    UserProfile(
      id: 'u1',
      name: 'Priya Sharma',
      age: 26,
      title: 'Product Manager',
      company: 'Razorpay',
      location: 'Bangalore, India',
      bio: 'Product thinker obsessed with building things people love. Runner, reader, and a hopeless devotee of South Indian filter coffee.',
      avatarUrl: '${_avatarBase}47',
      interests: ['Running', 'UX Design', 'Coffee', 'Travel', 'Podcasts'],
      education: 'IIM Ahmedabad — MBA',
      isVerified: true,
      isOnline: true,
      compatibilityScore: 94,
    ),
    UserProfile(
      id: 'u2',
      name: 'Kavya Nair',
      age: 27,
      title: 'Investment Analyst',
      company: 'Sequoia India',
      location: 'Mumbai, India',
      bio: 'Navigating markets and life with equal conviction. Classical dancer turned finance person. Weekend hiker. Terrible at cooking, excellent at ordering.',
      avatarUrl: '${_avatarBase}44',
      interests: ['Finance', 'Kathak', 'Hiking', 'Art', 'Wine'],
      education: 'SRCC Delhi — Economics',
      isVerified: true,
      isOnline: false,
      compatibilityScore: 89,
    ),
    UserProfile(
      id: 'u3',
      name: 'Ananya Iyer',
      age: 29,
      title: 'Founding Engineer',
      company: 'Setu (acquired)',
      location: 'Pune, India',
      bio: 'Ex-startup, now figuring out what\'s next. Love solving hard problems — both in code and in life. Will debate you on whether tabs or spaces matter.',
      avatarUrl: '${_avatarBase}43',
      interests: ['Open Source', 'Badminton', 'Cooking', 'Philosophy', 'Music'],
      education: 'BITS Pilani — CS',
      isVerified: true,
      isOnline: true,
      compatibilityScore: 86,
    ),
    UserProfile(
      id: 'u4',
      name: 'Meera Joshi',
      age: 25,
      title: 'UX Researcher',
      company: 'Google India',
      location: 'Hyderabad, India',
      bio: 'I study people for a living, which makes me either very empathetic or very weird. Bookworm. Amateur photographer. Serious about desserts.',
      avatarUrl: '${_avatarBase}45',
      interests: ['Psychology', 'Photography', 'Books', 'Yoga', 'Desserts'],
      education: 'NID Ahmedabad — Design',
      isVerified: false,
      isOnline: false,
      compatibilityScore: 82,
    ),
    UserProfile(
      id: 'u5',
      name: 'Shreya Kapoor',
      age: 28,
      title: 'Strategy Consultant',
      company: 'McKinsey & Co.',
      location: 'Delhi, India',
      bio: 'Flights, frameworks, and finding the best street food in every city I land in. Tennis player. Minimalist. Looking for deep conversations over chai.',
      avatarUrl: '${_avatarBase}46',
      interests: ['Strategy', 'Tennis', 'Travel', 'Writing', 'Chai'],
      education: 'ISB Hyderabad — MBA',
      isVerified: true,
      isOnline: true,
      compatibilityScore: 79,
    ),
  ];

  static final List<Conversation> conversations = [
    Conversation(
      id: 'c1',
      user: dailyMatches[0],
      lastMessage: ChatMessage(
        id: 'm1',
        senderId: 'u1',
        text: 'That chess analogy you used was actually perfect 😄',
        timestamp: DateTime.now().subtract(const Duration(minutes: 8)),
        isRead: false,
      ),
      unreadCount: 2,
    ),
    Conversation(
      id: 'c2',
      user: dailyMatches[2],
      lastMessage: ChatMessage(
        id: 'm2',
        senderId: 'me',
        text: 'Tabs. Final answer. No debate.',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        isRead: true,
      ),
      unreadCount: 0,
    ),
    Conversation(
      id: 'c3',
      user: dailyMatches[4],
      lastMessage: ChatMessage(
        id: 'm3',
        senderId: 'u5',
        text: 'You should try Farzi Café if you\'re ever in Delhi!',
        timestamp: DateTime.now().subtract(const Duration(hours: 14)),
        isRead: true,
      ),
      unreadCount: 0,
    ),
  ];

  static final Map<String, List<ChatMessage>> messages = {
    'c1': [
      ChatMessage(id: 'x1', senderId: 'u1', text: 'Hey! Your profile caught my eye 👀', timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 30))),
      ChatMessage(id: 'x2', senderId: 'me', text: 'Hi Priya! Likewise — a PM at Razorpay, that\'s exciting. What are you building these days?', timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 25))),
      ChatMessage(id: 'x3', senderId: 'u1', text: 'Can\'t share much, but it\'s in the payments infra space. You\'re a data scientist — do you ever think of it like a chess game? Every move has second-order effects.', timestamp: DateTime.now().subtract(const Duration(hours: 1, minutes: 10))),
      ChatMessage(id: 'x4', senderId: 'me', text: 'Always. I literally explain model evaluation to non-tech stakeholders using chess endgames haha', timestamp: DateTime.now().subtract(const Duration(minutes: 20))),
      ChatMessage(id: 'x5', senderId: 'u1', text: 'That chess analogy you used was actually perfect 😄', timestamp: DateTime.now().subtract(const Duration(minutes: 8)), isRead: false),
      ChatMessage(id: 'x6', senderId: 'u1', text: 'Would love to hear more about your work sometime ☕', timestamp: DateTime.now().subtract(const Duration(minutes: 7)), isRead: false),
    ],
    'c2': [
      ChatMessage(id: 'y1', senderId: 'u3', text: 'So. Tabs or spaces?', timestamp: DateTime.now().subtract(const Duration(hours: 3))),
      ChatMessage(id: 'y2', senderId: 'me', text: 'Tabs. Final answer. No debate.', timestamp: DateTime.now().subtract(const Duration(hours: 2))),
    ],
    'c3': [
      ChatMessage(id: 'z1', senderId: 'u5', text: 'Hey! Saw you\'re from Mumbai — ever visited Delhi?', timestamp: DateTime.now().subtract(const Duration(hours: 16))),
      ChatMessage(id: 'z2', senderId: 'me', text: 'A few times for work! Love the food there honestly', timestamp: DateTime.now().subtract(const Duration(hours: 15))),
      ChatMessage(id: 'z3', senderId: 'u5', text: 'You should try Farzi Café if you\'re ever in Delhi!', timestamp: DateTime.now().subtract(const Duration(hours: 14))),
    ],
  };
}
