import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String displayName;
  final int age;
  final String gender;
  final String pronoun;
  final String city;
  final String state;
  final bool showLocation;
  final String jobTitle;
  final String company;
  final String education;
  final String industry;
  final String incomeRange;
  final List<String> photoUrls;
  final String headline;
  final String bio;
  final String relationshipGoal;
  final String timeline;
  final List<String> interests;
  final String drinking;
  final String smoking;
  final String fitness;
  final String diet;
  final String pets;
  final String sleep;
  final String socialStyle;
  final List<String> values;
  final String personalityType;
  final String loveLanguage;
  final String conflictStyle;
  final String prefGender;
  final int prefAgeMin;
  final int prefAgeMax;
  final double maxDistance;
  final List<String> dealbreakers;
  final bool isVerified;
  final bool isOnline;
  final bool profileComplete;
  final DateTime createdAt;
  final DateTime lastActive;

  const UserModel({
    required this.uid,
    required this.email,
    this.displayName = '',
    this.age = 0,
    this.gender = '',
    this.pronoun = '',
    this.city = '',
    this.state = '',
    this.showLocation = true,
    this.jobTitle = '',
    this.company = '',
    this.education = '',
    this.industry = '',
    this.incomeRange = '',
    this.photoUrls = const [],
    this.headline = '',
    this.bio = '',
    this.relationshipGoal = '',
    this.timeline = '',
    this.interests = const [],
    this.drinking = '',
    this.smoking = '',
    this.fitness = '',
    this.diet = '',
    this.pets = '',
    this.sleep = '',
    this.socialStyle = '',
    this.values = const [],
    this.personalityType = '',
    this.loveLanguage = '',
    this.conflictStyle = '',
    this.prefGender = '',
    this.prefAgeMin = 22,
    this.prefAgeMax = 35,
    this.maxDistance = 100,
    this.dealbreakers = const [],
    this.isVerified = false,
    this.isOnline = false,
    this.profileComplete = false,
    required this.createdAt,
    required this.lastActive,
  });

  // ── From Firestore ──────────────────────────────────────────────────────────
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid:             doc.id,
      email:           d['email']          ?? '',
      displayName:     d['displayName']    ?? '',
      age:             d['age']            ?? 0,
      gender:          d['gender']         ?? '',
      pronoun:         d['pronoun']        ?? '',
      city:            d['city']           ?? '',
      state:           d['state']          ?? '',
      showLocation:    d['showLocation']   ?? true,
      jobTitle:        d['jobTitle']       ?? '',
      company:         d['company']        ?? '',
      education:       d['education']      ?? '',
      industry:        d['industry']       ?? '',
      incomeRange:     d['incomeRange']    ?? '',
      photoUrls:       List<String>.from(d['photoUrls'] ?? []),
      headline:        d['headline']       ?? '',
      bio:             d['bio']            ?? '',
      relationshipGoal:d['relationshipGoal'] ?? '',
      timeline:        d['timeline']       ?? '',
      interests:       List<String>.from(d['interests'] ?? []),
      drinking:        d['drinking']       ?? '',
      smoking:         d['smoking']        ?? '',
      fitness:         d['fitness']        ?? '',
      diet:            d['diet']           ?? '',
      pets:            d['pets']           ?? '',
      sleep:           d['sleep']          ?? '',
      socialStyle:     d['socialStyle']    ?? '',
      values:          List<String>.from(d['values'] ?? []),
      personalityType: d['personalityType'] ?? '',
      loveLanguage:    d['loveLanguage']   ?? '',
      conflictStyle:   d['conflictStyle']  ?? '',
      prefGender:      d['prefGender']     ?? '',
      prefAgeMin:      d['prefAgeMin']     ?? 22,
      prefAgeMax:      d['prefAgeMax']     ?? 35,
      maxDistance:     (d['maxDistance'] ?? 100).toDouble(),
      dealbreakers:    List<String>.from(d['dealbreakers'] ?? []),
      isVerified:      d['isVerified']     ?? false,
      isOnline:        d['isOnline']       ?? false,
      profileComplete: d['profileComplete'] ?? false,
      createdAt:       (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastActive:      (d['lastActive'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // ── To Firestore ────────────────────────────────────────────────────────────
  Map<String, dynamic> toFirestore() => {
    'email':            email,
    'displayName':      displayName,
    'age':              age,
    'gender':           gender,
    'pronoun':          pronoun,
    'city':             city,
    'state':            state,
    'showLocation':     showLocation,
    'jobTitle':         jobTitle,
    'company':          company,
    'education':        education,
    'industry':         industry,
    'incomeRange':      incomeRange,
    'photoUrls':        photoUrls,
    'headline':         headline,
    'bio':              bio,
    'relationshipGoal': relationshipGoal,
    'timeline':         timeline,
    'interests':        interests,
    'drinking':         drinking,
    'smoking':          smoking,
    'fitness':          fitness,
    'diet':             diet,
    'pets':             pets,
    'sleep':            sleep,
    'socialStyle':      socialStyle,
    'values':           values,
    'personalityType':  personalityType,
    'loveLanguage':     loveLanguage,
    'conflictStyle':    conflictStyle,
    'prefGender':       prefGender,
    'prefAgeMin':       prefAgeMin,
    'prefAgeMax':       prefAgeMax,
    'maxDistance':      maxDistance,
    'dealbreakers':     dealbreakers,
    'isVerified':       isVerified,
    'isOnline':         isOnline,
    'profileComplete':  profileComplete,
    'createdAt':        Timestamp.fromDate(createdAt),
    'lastActive':       Timestamp.fromDate(lastActive),
  };

  // ── CopyWith ────────────────────────────────────────────────────────────────
  UserModel copyWith({
    String? displayName, int? age, String? gender, String? pronoun,
    String? city, String? state, bool? showLocation,
    String? jobTitle, String? company, String? education,
    String? industry, String? incomeRange, List<String>? photoUrls,
    String? headline, String? bio, String? relationshipGoal,
    String? timeline, List<String>? interests,
    String? drinking, String? smoking, String? fitness,
    String? diet, String? pets, String? sleep, String? socialStyle,
    List<String>? values, String? personalityType, String? loveLanguage,
    String? conflictStyle, String? prefGender,
    int? prefAgeMin, int? prefAgeMax, double? maxDistance,
    List<String>? dealbreakers, bool? isVerified, bool? isOnline,
    bool? profileComplete, DateTime? lastActive,
  }) => UserModel(
    uid: uid, email: email,
    displayName:      displayName      ?? this.displayName,
    age:              age              ?? this.age,
    gender:           gender           ?? this.gender,
    pronoun:          pronoun          ?? this.pronoun,
    city:             city             ?? this.city,
    state:            state            ?? this.state,
    showLocation:     showLocation     ?? this.showLocation,
    jobTitle:         jobTitle         ?? this.jobTitle,
    company:          company          ?? this.company,
    education:        education        ?? this.education,
    industry:         industry         ?? this.industry,
    incomeRange:      incomeRange      ?? this.incomeRange,
    photoUrls:        photoUrls        ?? this.photoUrls,
    headline:         headline         ?? this.headline,
    bio:              bio              ?? this.bio,
    relationshipGoal: relationshipGoal ?? this.relationshipGoal,
    timeline:         timeline         ?? this.timeline,
    interests:        interests        ?? this.interests,
    drinking:         drinking         ?? this.drinking,
    smoking:          smoking          ?? this.smoking,
    fitness:          fitness          ?? this.fitness,
    diet:             diet             ?? this.diet,
    pets:             pets             ?? this.pets,
    sleep:            sleep            ?? this.sleep,
    socialStyle:      socialStyle      ?? this.socialStyle,
    values:           values           ?? this.values,
    personalityType:  personalityType  ?? this.personalityType,
    loveLanguage:     loveLanguage     ?? this.loveLanguage,
    conflictStyle:    conflictStyle    ?? this.conflictStyle,
    prefGender:       prefGender       ?? this.prefGender,
    prefAgeMin:       prefAgeMin       ?? this.prefAgeMin,
    prefAgeMax:       prefAgeMax       ?? this.prefAgeMax,
    maxDistance:      maxDistance      ?? this.maxDistance,
    dealbreakers:     dealbreakers     ?? this.dealbreakers,
    isVerified:       isVerified       ?? this.isVerified,
    isOnline:         isOnline         ?? this.isOnline,
    profileComplete:  profileComplete  ?? this.profileComplete,
    createdAt:        createdAt,
    lastActive:       lastActive       ?? this.lastActive,
  );
}
