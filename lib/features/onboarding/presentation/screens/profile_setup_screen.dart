import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/auth_providers.dart';

// ─── Step metadata ────────────────────────────────────────────────────────────
const _totalSteps = 10;

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});
  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen>
    with TickerProviderStateMixin {
  int _step = 0;
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  // ── Step 1: Basic info
  final _nameCtrl  = TextEditingController();
  final _ageCtrl   = TextEditingController();
  String? _gender;
  String? _pronoun;

  // ── Step 2: Location
  final _cityCtrl  = TextEditingController();
  final _stateCtrl = TextEditingController();
  bool _showLocation = true;

  // ── Step 3: Career & Education
  final _titleCtrl   = TextEditingController();
  final _companyCtrl = TextEditingController();
  final _eduCtrl     = TextEditingController();
  String? _industry;
  String? _incomeRange;

  // ── Step 4: Photos (simulated slots)
  final List<String?> _photos = List.filled(6, null);

  // ── Step 5: Bio
  final _bioCtrl     = TextEditingController();
  final _headlineCtrl = TextEditingController();

  // ── Step 6: Relationship goals
  String? _relationshipGoal;
  String? _timelineGoal;

  // ── Step 7: Hobbies & Interests
  final Set<String> _interests = {};

  // ── Step 8: Lifestyle
  String? _drinking;
  String? _smoking;
  String? _fitness;
  String? _diet;
  String? _pets;
  String? _sleep;
  String? _socialStyle;

  // ── Step 9: Personality & Values
  final Set<String> _values    = {};
  String? _personalityType;
  String? _loveLanguage;
  String? _conflictStyle;

  // ── Step 10: Partner preferences
  RangeValues _ageRange = const RangeValues(23, 35);
  double _maxDistance   = 100;
  final Set<String> _dealbreakers = {};
  String? _prefGender;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 320),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _nameCtrl.dispose(); _ageCtrl.dispose();
    _cityCtrl.dispose(); _stateCtrl.dispose();
    _titleCtrl.dispose(); _companyCtrl.dispose(); _eduCtrl.dispose();
    _bioCtrl.dispose(); _headlineCtrl.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    await _fadeCtrl.reverse();
    setState(() {
      if (_step < _totalSteps - 1) _step++;
    });
    _fadeCtrl.forward();
  }

  Future<void> _back() async {
    if (_step == 0) { context.go('/login'); return; }
    await _fadeCtrl.reverse();
    setState(() => _step--);
    _fadeCtrl.forward();
  }

  bool _saving = false;

  Future<void> _finish() async {
    setState(() => _saving = true);
    try {
      await ref.read(userServiceProvider).saveProfileSetup(
        displayName:      _nameCtrl.text.trim(),
        age:              int.tryParse(_ageCtrl.text.trim()) ?? 0,
        gender:           _gender ?? '',
        pronoun:          _pronoun ?? '',
        city:             _cityCtrl.text.trim(),
        state:            _stateCtrl.text.trim(),
        showLocation:     _showLocation,
        jobTitle:         _titleCtrl.text.trim(),
        company:          _companyCtrl.text.trim(),
        education:        _eduCtrl.text.trim(),
        industry:         _industry ?? '',
        incomeRange:      _incomeRange ?? '',
        headline:         _headlineCtrl.text.trim(),
        bio:              _bioCtrl.text.trim(),
        relationshipGoal: _relationshipGoal ?? '',
        timeline:         _timelineGoal ?? '',
        interests:        _interests.toList(),
        drinking:         _drinking ?? '',
        smoking:          _smoking ?? '',
        fitness:          _fitness ?? '',
        diet:             _diet ?? '',
        pets:             _pets ?? '',
        sleep:            _sleep ?? '',
        socialStyle:      _socialStyle ?? '',
        values:           _values.toList(),
        personalityType:  _personalityType ?? '',
        loveLanguage:     _loveLanguage ?? '',
        conflictStyle:    _conflictStyle ?? '',
        prefGender:       _prefGender ?? '',
        prefAgeMin:       _ageRange.start.round(),
        prefAgeMax:       _ageRange.end.round(),
        maxDistance:      _maxDistance,
        dealbreakers:     _dealbreakers.toList(),
      );
      if (mounted) context.go('/home');
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to save profile: $e'),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(step: _step, onBack: _back),
            _ProgressBar(step: _step, total: _totalSteps),
            Expanded(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: _buildStep(),
              ),
            ),
            _BottomBar(
              step: _step,
              total: _totalSteps,
              onNext: _step == _totalSteps - 1 ? _finish : _next,
              canSkip: _isSkippable(_step),
              onSkip: _next,
              isLoading: _saving,
            ),
          ],
        ),
      ),
    );
  }

  bool _isSkippable(int step) => [4, 5, 9].contains(step);

  Widget _buildStep() {
    switch (_step) {
      case 0:  return _StepBasicInfo(
        nameCtrl: _nameCtrl, ageCtrl: _ageCtrl,
        gender: _gender, pronoun: _pronoun,
        onGender: (v) => setState(() => _gender = v),
        onPronoun: (v) => setState(() => _pronoun = v),
      );
      case 1:  return _StepLocation(
        cityCtrl: _cityCtrl, stateCtrl: _stateCtrl,
        showLocation: _showLocation,
        onToggle: (v) => setState(() => _showLocation = v),
      );
      case 2:  return _StepCareer(
        titleCtrl: _titleCtrl, companyCtrl: _companyCtrl,
        eduCtrl: _eduCtrl,
        industry: _industry, incomeRange: _incomeRange,
        onIndustry: (v) => setState(() => _industry = v),
        onIncome: (v) => setState(() => _incomeRange = v),
      );
      case 3:  return _StepPhotos(
        photos: _photos,
        onAdd: (i) => setState(() => _photos[i] = 'filled'),
        onRemove: (i) => setState(() => _photos[i] = null),
      );
      case 4:  return _StepBio(
        bioCtrl: _bioCtrl, headlineCtrl: _headlineCtrl,
      );
      case 5:  return _StepRelationshipGoals(
        goal: _relationshipGoal, timeline: _timelineGoal,
        onGoal: (v) => setState(() => _relationshipGoal = v),
        onTimeline: (v) => setState(() => _timelineGoal = v),
      );
      case 6:  return _StepInterests(
        selected: _interests,
        onToggle: (v) => setState(() {
          _interests.contains(v) ? _interests.remove(v) : _interests.add(v);
        }),
      );
      case 7:  return _StepLifestyle(
        drinking: _drinking, smoking: _smoking,
        fitness: _fitness, diet: _diet, pets: _pets,
        sleep: _sleep, socialStyle: _socialStyle,
        onDrinking: (v) => setState(() => _drinking = v),
        onSmoking: (v) => setState(() => _smoking = v),
        onFitness: (v) => setState(() => _fitness = v),
        onDiet: (v) => setState(() => _diet = v),
        onPets: (v) => setState(() => _pets = v),
        onSleep: (v) => setState(() => _sleep = v),
        onSocial: (v) => setState(() => _socialStyle = v),
      );
      case 8:  return _StepPersonality(
        values: _values, personalityType: _personalityType,
        loveLanguage: _loveLanguage, conflictStyle: _conflictStyle,
        onValue: (v) => setState(() {
          _values.contains(v) ? _values.remove(v) : _values.add(v);
        }),
        onPersonality: (v) => setState(() => _personalityType = v),
        onLoveLanguage: (v) => setState(() => _loveLanguage = v),
        onConflict: (v) => setState(() => _conflictStyle = v),
      );
      case 9:  return _StepPreferences(
        ageRange: _ageRange, maxDistance: _maxDistance,
        dealbreakers: _dealbreakers, prefGender: _prefGender,
        onAgeRange: (v) => setState(() => _ageRange = v),
        onDistance: (v) => setState(() => _maxDistance = v),
        onDealbreaker: (v) => setState(() {
          _dealbreakers.contains(v)
              ? _dealbreakers.remove(v) : _dealbreakers.add(v);
        }),
        onGender: (v) => setState(() => _prefGender = v),
      );
      default: return const SizedBox();
    }
  }
}

// ─── Shared widgets ────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final int step;
  final VoidCallback onBack;
  const _TopBar({required this.step, required this.onBack});

  static const _titles = [
    'The Basics', 'Your Location', 'Career & Education',
    'Your Photos', 'About You', 'What You\'re Looking For',
    'Interests & Hobbies', 'Your Lifestyle', 'Personality & Values',
    'Partner Preferences',
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 22),
            color: AppColors.primary,
            onPressed: onBack,
          ),
          Expanded(
            child: Text(
              _titles[step],
              textAlign: TextAlign.center,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 20, fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int step, total;
  const _ProgressBar({required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (step + 1) / total,
              minHeight: 4,
              backgroundColor: AppColors.divider,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Step ${step + 1} of $total',
              style: GoogleFonts.dmSans(
                fontSize: 11, color: AppColors.textHint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int step, total;
  final VoidCallback onNext;
  final bool canSkip;
  final VoidCallback onSkip;
  final bool isLoading;
  const _BottomBar({
    required this.step, required this.total,
    required this.onNext, required this.canSkip,
    required this.onSkip, this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isLast = step == total - 1;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20, 12, 20, MediaQuery.of(context).padding.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ElevatedButton(
            onPressed: isLoading ? null : onNext,
            child: isLoading
                ? const SizedBox(height: 20, width: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : Text(isLast ? 'Finish & Find Matches ✦' : 'Continue'),
          ),
          if (canSkip) ...[
            const SizedBox(height: 10),
            TextButton(
              onPressed: isLoading ? null : onSkip,
              child: Text('Skip for now',
                  style: GoogleFonts.dmSans(
                      color: AppColors.textHint, fontSize: 13)),
            ),
          ],
        ],
      ),
    );
  }
}

class _StepLabel extends StatelessWidget {
  final String text;
  const _StepLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Text(
      text,
      style: GoogleFonts.cormorantGaramond(
        fontSize: 28, fontWeight: FontWeight.w600,
        color: AppColors.textPrimary, height: 1.2,
      ),
    ),
  );
}

class _SubLabel extends StatelessWidget {
  final String text;
  const _SubLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Text(
      text,
      style: GoogleFonts.dmSans(
        fontSize: 14, color: AppColors.textSecond, height: 1.5,
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 10),
    child: Text(
      text,
      style: GoogleFonts.dmSans(
        fontSize: 13, fontWeight: FontWeight.w600,
        color: AppColors.textSecond, letterSpacing: 0.5,
      ),
    ),
  );
}

// Pill choice buttons — single select
class _PillGroup extends StatelessWidget {
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelect;
  final bool wrap;
  const _PillGroup({
    required this.options, required this.selected,
    required this.onSelect, this.wrap = true,
  });

  @override
  Widget build(BuildContext context) {
    final pills = options.map((o) {
      final active = o == selected;
      return GestureDetector(
        onTap: () => onSelect(o),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: active ? AppColors.primary : AppColors.divider,
              width: 1.5,
            ),
          ),
          child: Text(
            o,
            style: GoogleFonts.dmSans(
              fontSize: 13, fontWeight: FontWeight.w500,
              color: active ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      );
    }).toList();

    if (wrap) {
      return Wrap(spacing: 8, runSpacing: 8, children: pills);
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: pills
            .expand((p) => [p, const SizedBox(width: 8)])
            .toList(),
      ),
    );
  }
}

// Multi-select chip grid
class _ChipGrid extends StatelessWidget {
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final int? maxSelect;
  const _ChipGrid({
    required this.options, required this.selected,
    required this.onToggle, this.maxSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: options.map((o) {
        final active = selected.contains(o);
        final atMax = maxSelect != null && selected.length >= maxSelect! && !active;
        return GestureDetector(
          onTap: atMax ? null : () => onToggle(o),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: active ? AppColors.accentSoft : AppColors.surface,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: active ? AppColors.accent : AppColors.divider,
                width: active ? 1.5 : 1,
              ),
            ),
            child: Text(
              o,
              style: GoogleFonts.dmSans(
                fontSize: 13, fontWeight: FontWeight.w500,
                color: active
                    ? AppColors.accent
                    : atMax
                        ? AppColors.textHint
                        : AppColors.textPrimary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ─── Step 1: Basic Info ────────────────────────────────────────────────────────
class _StepBasicInfo extends StatelessWidget {
  final TextEditingController nameCtrl, ageCtrl;
  final String? gender, pronoun;
  final ValueChanged<String> onGender, onPronoun;
  const _StepBasicInfo({
    required this.nameCtrl, required this.ageCtrl,
    required this.gender, required this.pronoun,
    required this.onGender, required this.onPronoun,
  });

  @override
  Widget build(BuildContext context) {
    return _ScrollPad(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepLabel('Let\'s start with\nthe basics.'),
        const _SubLabel('This helps us personalise your experience.'),
        TextField(
          controller: nameCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Your full name',
            prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: ageCtrl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: 'Your age',
            prefixIcon: Icon(Icons.cake_outlined, size: 20),
          ),
        ),
        const _SectionTitle('I identify as'),
        _PillGroup(
          options: ['Man', 'Woman', 'Non-binary', 'Prefer to self-describe'],
          selected: gender,
          onSelect: onGender,
        ),
        const _SectionTitle('My pronouns'),
        _PillGroup(
          options: ['He/Him', 'She/Her', 'They/Them', 'Other'],
          selected: pronoun,
          onSelect: onPronoun,
        ),
      ],
    ));
  }
}

// ─── Step 2: Location ─────────────────────────────────────────────────────────
class _StepLocation extends StatelessWidget {
  final TextEditingController cityCtrl, stateCtrl;
  final bool showLocation;
  final ValueChanged<bool> onToggle;
  const _StepLocation({
    required this.cityCtrl, required this.stateCtrl,
    required this.showLocation, required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return _ScrollPad(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepLabel('Where are\nyou based?'),
        const _SubLabel('Used to find nearby matches. We never share your exact address.'),
        TextField(
          controller: cityCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'City (e.g. Mumbai)',
            prefixIcon: Icon(Icons.location_city_outlined, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: stateCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'State (e.g. Maharashtra)',
            prefixIcon: Icon(Icons.map_outlined, size: 20),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            children: [
              const Icon(Icons.visibility_outlined,
                  size: 20, color: AppColors.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Show my location on profile',
                        style: GoogleFonts.dmSans(
                            fontSize: 14, fontWeight: FontWeight.w500)),
                    Text('Displays city-level info only',
                        style: GoogleFonts.dmSans(
                            fontSize: 12, color: AppColors.textHint)),
                  ],
                ),
              ),
              Switch(
                value: showLocation,
                onChanged: onToggle,
                activeColor: AppColors.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.accentSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.shield_outlined,
                  size: 18, color: AppColors.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your exact location is never shared with other users.',
                  style: GoogleFonts.dmSans(
                      fontSize: 13, color: AppColors.accent, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ],
    ));
  }
}

// ─── Step 3: Career & Education ───────────────────────────────────────────────
class _StepCareer extends StatelessWidget {
  final TextEditingController titleCtrl, companyCtrl, eduCtrl;
  final String? industry, incomeRange;
  final ValueChanged<String> onIndustry, onIncome;

  const _StepCareer({
    required this.titleCtrl, required this.companyCtrl,
    required this.eduCtrl, required this.industry,
    required this.incomeRange, required this.onIndustry,
    required this.onIncome,
  });

  static const _industries = [
    'Technology', 'Finance & Banking', 'Consulting', 'Healthcare',
    'Law', 'Marketing', 'Design & Creative', 'Education',
    'Entrepreneurship', 'Media & Content', 'Government & Policy',
    'Real Estate', 'Manufacturing', 'Other',
  ];

  static const _incomeRanges = [
    'Prefer not to say', 'Under ₹10L', '₹10L–₹20L',
    '₹20L–₹50L', '₹50L–₹1Cr', '₹1Cr+',
  ];

  @override
  Widget build(BuildContext context) {
    return _ScrollPad(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepLabel('Your career\n& education.'),
        const _SubLabel('Professional context matters for meaningful matches.'),
        TextField(
          controller: titleCtrl,
          decoration: const InputDecoration(
            hintText: 'Job title (e.g. Product Manager)',
            prefixIcon: Icon(Icons.work_outline_rounded, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: companyCtrl,
          decoration: const InputDecoration(
            hintText: 'Company / Organisation',
            prefixIcon: Icon(Icons.business_outlined, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: eduCtrl,
          decoration: const InputDecoration(
            hintText: 'Education (e.g. IIT Bombay — CS)',
            prefixIcon: Icon(Icons.school_outlined, size: 20),
          ),
        ),
        const _SectionTitle('Industry'),
        _PillGroup(
          options: _industries,
          selected: industry,
          onSelect: onIndustry,
        ),
        const _SectionTitle('Annual income (optional)'),
        _PillGroup(
          options: _incomeRanges,
          selected: incomeRange,
          onSelect: onIncome,
        ),
      ],
    ));
  }
}

// ─── Step 4: Photos ───────────────────────────────────────────────────────────
class _StepPhotos extends StatelessWidget {
  final List<String?> photos;
  final ValueChanged<int> onAdd, onRemove;
  const _StepPhotos({
    required this.photos, required this.onAdd, required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final filled = photos.where((p) => p != null).length;
    return _ScrollPad(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepLabel('Add your\nbest photos.'),
        const _SubLabel('Profiles with 4+ photos get 3× more connections. First photo is your main display picture.'),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10,
            childAspectRatio: 0.85,
          ),
          itemCount: 6,
          itemBuilder: (_, i) => _PhotoSlot(
            index: i,
            filled: photos[i] != null,
            isMain: i == 0,
            onAdd: () => onAdd(i),
            onRemove: () => onRemove(i),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Container(
              width: 8, height: 8,
              decoration: BoxDecoration(
                color: filled >= 2 ? AppColors.online : AppColors.textHint,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$filled / 6 photos added${filled < 2 ? ' — add at least 2' : ''}',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: filled >= 2 ? AppColors.online : AppColors.textHint,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceWarm,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Photo tips',
                  style: GoogleFonts.dmSans(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...[
                '✓  Clear face visible in first photo',
                '✓  Include a full-body or lifestyle shot',
                '✓  Real photos only — no filters or heavy edits',
                '✗  No group photos as your main picture',
              ].map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(t,
                    style: GoogleFonts.dmSans(
                        fontSize: 12, color: AppColors.textSecond)),
              )),
            ],
          ),
        ),
      ],
    ));
  }
}

class _PhotoSlot extends StatelessWidget {
  final int index;
  final bool filled, isMain;
  final VoidCallback onAdd, onRemove;
  const _PhotoSlot({
    required this.index, required this.filled,
    required this.isMain, required this.onAdd, required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: filled ? onRemove : onAdd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: filled ? AppColors.primary.withOpacity(0.08) : AppColors.surfaceWarm,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: filled ? AppColors.primary.withOpacity(0.3) : AppColors.divider,
            width: 1.5,
          ),
        ),
        child: Stack(
          children: [
            if (filled)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.image_rounded,
                        size: 32, color: AppColors.primary.withOpacity(0.4)),
                    const SizedBox(height: 4),
                    Text('Photo ${index + 1}',
                        style: GoogleFonts.dmSans(
                            fontSize: 11, color: AppColors.primary)),
                  ],
                ),
              )
            else
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded,
                        size: 28, color: AppColors.textHint),
                    if (isMain)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('Main',
                            style: GoogleFonts.dmSans(
                                fontSize: 11, color: AppColors.textHint)),
                      ),
                  ],
                ),
              ),
            if (isMain)
              Positioned(
                top: 6, left: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('Main',
                      style: GoogleFonts.dmSans(
                          fontSize: 9, color: Colors.white,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            if (filled)
              Positioned(
                top: 6, right: 6,
                child: Container(
                  width: 22, height: 22,
                  decoration: const BoxDecoration(
                    color: Colors.red, shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded,
                      size: 14, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Step 5: Bio ──────────────────────────────────────────────────────────────
class _StepBio extends StatefulWidget {
  final TextEditingController bioCtrl, headlineCtrl;
  const _StepBio({required this.bioCtrl, required this.headlineCtrl});
  @override
  State<_StepBio> createState() => _StepBioState();
}

class _StepBioState extends State<_StepBio> {
  @override
  Widget build(BuildContext context) {
    return _ScrollPad(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepLabel('Tell your\nstory.'),
        const _SubLabel('A good bio gets 5× more messages. Be genuine — be you.'),
        TextField(
          controller: widget.headlineCtrl,
          maxLength: 60,
          decoration: const InputDecoration(
            hintText: 'Headline (e.g. Builder of things, reader of books)',
            prefixIcon: Icon(Icons.title_rounded, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: widget.bioCtrl,
          maxLines: 5,
          maxLength: 400,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Write something that captures who you are — your work, passions, what makes you laugh, what you\'re looking for...',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${widget.bioCtrl.text.length}/400 characters',
          style: GoogleFonts.dmSans(fontSize: 12, color: AppColors.textHint),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceWarm,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Prompts to get started',
                  style: GoogleFonts.dmSans(
                      fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              ...[
                '💡 What\'s something most people don\'t know about you?',
                '💡 What does a perfect Sunday look like for you?',
                '💡 What are you obsessively curious about right now?',
                '💡 The best decision you ever made?',
              ].map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(t,
                    style: GoogleFonts.dmSans(
                        fontSize: 12, color: AppColors.textSecond,
                        height: 1.4)),
              )),
            ],
          ),
        ),
      ],
    ));
  }
}

// ─── Step 6: Relationship Goals ───────────────────────────────────────────────
class _StepRelationshipGoals extends StatelessWidget {
  final String? goal, timeline;
  final ValueChanged<String> onGoal, onTimeline;
  const _StepRelationshipGoals({
    required this.goal, required this.timeline,
    required this.onGoal, required this.onTimeline,
  });

  static const _goals = [
    ('💍', 'Marriage', 'Looking for a life partner'),
    ('💑', 'Long-term', 'Serious relationship'),
    ('🌱', 'Open to anything', 'See where it goes'),
    ('👫', 'Dating', 'Casual but meaningful'),
    ('🤝', 'Friends first', 'Build connection slowly'),
  ];

  static const _timelines = [
    'Within a year', '1–2 years', '2–4 years',
    'No rush', 'Not sure yet',
  ];

  @override
  Widget build(BuildContext context) {
    return _ScrollPad(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepLabel('What are you\nlooking for?'),
        const _SubLabel('Be honest — this helps us match you with aligned people.'),
        ..._goals.map((g) {
          final active = goal == g.$2;
          return GestureDetector(
            onTap: () => onGoal(g.$2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: active ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: active ? AppColors.primary : AppColors.divider,
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Text(g.$1, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.$2,
                          style: GoogleFonts.dmSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: active
                                  ? Colors.white
                                  : AppColors.textPrimary)),
                      Text(g.$3,
                          style: GoogleFonts.dmSans(
                              fontSize: 12,
                              color: active
                                  ? Colors.white70
                                  : AppColors.textSecond)),
                    ],
                  ),
                  const Spacer(),
                  Icon(
                    active
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    size: 20,
                    color: active ? Colors.white : AppColors.textHint,
                  ),
                ],
              ),
            ),
          );
        }),
        const _SectionTitle('Your timeline'),
        _PillGroup(
          options: _timelines,
          selected: timeline,
          onSelect: onTimeline,
        ),
      ],
    ));
  }
}

// ─── Step 7: Interests ────────────────────────────────────────────────────────
class _StepInterests extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  const _StepInterests({required this.selected, required this.onToggle});

  static const _categories = {
    'Sports & Fitness 🏃': [
      'Running', 'Cricket', 'Football', 'Badminton', 'Tennis',
      'Swimming', 'Cycling', 'Yoga', 'Gym', 'Hiking', 'Trekking',
      'Basketball', 'Chess', 'Kabaddi',
    ],
    'Arts & Culture 🎨': [
      'Music', 'Drawing', 'Photography', 'Dance', 'Theatre',
      'Pottery', 'Painting', 'Sculpture', 'Fashion', 'Architecture',
    ],
    'Food & Drinks 🍜': [
      'Cooking', 'Baking', 'Coffee', 'Wine', 'Street Food',
      'Fine Dining', 'Biryani', 'Chaat', 'Vegan Food', 'Cocktails',
    ],
    'Travel & Outdoors 🌏': [
      'Backpacking', 'Road Trips', 'Beach', 'Mountains',
      'International Travel', 'Camping', 'Solo Travel',
    ],
    'Mind & Learning 📚': [
      'Reading', 'Writing', 'Philosophy', 'Spirituality',
      'Meditation', 'Science', 'History', 'Psychology', 'Startups',
      'Investing', 'Politics', 'Language Learning',
    ],
    'Entertainment 🎬': [
      'Movies', 'Anime', 'Gaming', 'Podcasts', 'Comedy',
      'Documentaries', 'K-Drama', 'Bollywood', 'Web Series',
    ],
  };

  @override
  Widget build(BuildContext context) {
    return _ScrollPad(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepLabel('Your interests\n& hobbies.'),
        _SubLabel(
          'Pick up to 15 things you love.  ${selected.length}/15 selected',
        ),
        ..._categories.entries.map((entry) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionTitle(entry.key),
            _ChipGrid(
              options: entry.value,
              selected: selected,
              onToggle: onToggle,
              maxSelect: 15,
            ),
          ],
        )),
      ],
    ));
  }
}

// ─── Step 8: Lifestyle ────────────────────────────────────────────────────────
class _StepLifestyle extends StatelessWidget {
  final String? drinking, smoking, fitness, diet, pets, sleep, socialStyle;
  final ValueChanged<String> onDrinking, onSmoking, onFitness,
      onDiet, onPets, onSleep, onSocial;

  const _StepLifestyle({
    required this.drinking, required this.smoking, required this.fitness,
    required this.diet, required this.pets, required this.sleep,
    required this.socialStyle, required this.onDrinking, required this.onSmoking,
    required this.onFitness, required this.onDiet, required this.onPets,
    required this.onSleep, required this.onSocial,
  });

  @override
  Widget build(BuildContext context) {
    return _ScrollPad(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepLabel('Your\nlifestyle.'),
        const _SubLabel('Day-to-day habits make or break compatibility.'),
        const _SectionTitle('🍷  Drinking'),
        _PillGroup(
          options: ['Never', 'Rarely', 'Socially', 'Regularly'],
          selected: drinking, onSelect: onDrinking,
        ),
        const _SectionTitle('🚬  Smoking'),
        _PillGroup(
          options: ['Never', 'Occasionally', 'Regularly', 'Trying to quit'],
          selected: smoking, onSelect: onSmoking,
        ),
        const _SectionTitle('💪  Fitness'),
        _PillGroup(
          options: ['Not really', 'Light activity', '3× a week', 'Daily workout'],
          selected: fitness, onSelect: onFitness,
        ),
        const _SectionTitle('🥗  Diet'),
        _PillGroup(
          options: ['Veg', 'Non-Veg', 'Vegan', 'Eggetarian', 'Jain', 'No preference'],
          selected: diet, onSelect: onDiet,
        ),
        const _SectionTitle('🐾  Pets'),
        _PillGroup(
          options: ['Have pets', 'Love pets', 'Allergic', 'Not a fan', 'Indifferent'],
          selected: pets, onSelect: onPets,
        ),
        const _SectionTitle('🌙  Sleep schedule'),
        _PillGroup(
          options: ['Early bird', 'Night owl', 'Depends on the day'],
          selected: sleep, onSelect: onSleep,
        ),
        const _SectionTitle('🎉  Social style'),
        _PillGroup(
          options: ['Homebody', 'Ambivert', 'Social butterfly', 'Selective'],
          selected: socialStyle, onSelect: onSocial,
        ),
      ],
    ));
  }
}

// ─── Step 9: Personality & Values ─────────────────────────────────────────────
class _StepPersonality extends StatelessWidget {
  final Set<String> values;
  final String? personalityType, loveLanguage, conflictStyle;
  final ValueChanged<String> onValue, onPersonality, onLoveLanguage, onConflict;

  const _StepPersonality({
    required this.values, required this.personalityType,
    required this.loveLanguage, required this.conflictStyle,
    required this.onValue, required this.onPersonality,
    required this.onLoveLanguage, required this.onConflict,
  });

  static const _values = [
    'Family', 'Ambition', 'Honesty', 'Adventure', 'Kindness',
    'Loyalty', 'Creativity', 'Faith', 'Freedom', 'Stability',
    'Growth', 'Humor', 'Empathy', 'Tradition', 'Independence',
    'Community', 'Health', 'Wealth', 'Minimalism', 'Spirituality',
  ];

  static const _personalities = [
    ('🧠', 'Analytical — logical, data-driven'),
    ('💡', 'Creative — ideas, imagination'),
    ('🤝', 'Empathetic — feeling, people-first'),
    ('🎯', 'Driven — goals, achievement'),
    ('😄', 'Playful — humor, spontaneous'),
    ('🌿', 'Calm — easy-going, laid back'),
  ];

  static const _loveLanguages = [
    ('🗣️', 'Words of Affirmation'),
    ('🎁', 'Gift Giving'),
    ('🤗', 'Physical Touch'),
    ('🛠️', 'Acts of Service'),
    ('⏰', 'Quality Time'),
  ];

  static const _conflictStyles = [
    'Talk it out immediately',
    'Need time to process first',
    'Prefer written communication',
    'Avoid conflict naturally',
    'Address it but move on fast',
  ];

  @override
  Widget build(BuildContext context) {
    return _ScrollPad(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepLabel('Personality\n& values.'),
        const _SubLabel('This powers our deepest compatibility insights.'),

        const _SectionTitle('MY CORE VALUES  (pick up to 6)'),
        _ChipGrid(
          options: _values,
          selected: values,
          onToggle: onValue,
          maxSelect: 6,
        ),

        const _SectionTitle('MY PERSONALITY TYPE'),
        Column(
          children: _personalities.map((p) {
            final active = personalityType == p.$2.split(' — ').first;
            return GestureDetector(
              onTap: () => onPersonality(p.$2.split(' — ').first),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active ? AppColors.primary : AppColors.divider,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Text(p.$1, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Text(p.$2,
                        style: GoogleFonts.dmSans(
                          fontSize: 13, fontWeight: FontWeight.w500,
                          color: active ? Colors.white : AppColors.textPrimary,
                        )),
                    const Spacer(),
                    if (active)
                      const Icon(Icons.check_rounded,
                          size: 18, color: Colors.white),
                  ],
                ),
              ),
            );
          }).toList(),
        ),

        const _SectionTitle('MY LOVE LANGUAGE'),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: _loveLanguages.map((l) {
            final active = loveLanguage == l.$2;
            return GestureDetector(
              onTap: () => onLoveLanguage(l.$2),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: active ? AppColors.accentSoft : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active ? AppColors.accent : AppColors.divider,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.$1, style: const TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text(l.$2,
                        style: GoogleFonts.dmSans(
                          fontSize: 13, fontWeight: FontWeight.w500,
                          color: active ? AppColors.accent : AppColors.textPrimary,
                        )),
                  ],
                ),
              ),
            );
          }).toList(),
        ),

        const _SectionTitle('HOW I HANDLE CONFLICT'),
        _PillGroup(
          options: _conflictStyles,
          selected: conflictStyle,
          onSelect: onConflict,
        ),
      ],
    ));
  }
}

// ─── Step 10: Partner Preferences ─────────────────────────────────────────────
class _StepPreferences extends StatelessWidget {
  final RangeValues ageRange;
  final double maxDistance;
  final Set<String> dealbreakers;
  final String? prefGender;
  final ValueChanged<RangeValues> onAgeRange;
  final ValueChanged<double> onDistance;
  final ValueChanged<String> onDealbreaker, onGender;

  const _StepPreferences({
    required this.ageRange, required this.maxDistance,
    required this.dealbreakers, required this.prefGender,
    required this.onAgeRange, required this.onDistance,
    required this.onDealbreaker, required this.onGender,
  });

  static const _dealbreakersOptions = [
    'Different religion', 'Smoker', 'Has kids', 'Wants kids',
    'Long distance', 'Different dietary preference',
    'Extreme age gap', 'Not career-focused',
    'Introvert/Extrovert mismatch', 'Alcohol incompatibility',
  ];

  @override
  Widget build(BuildContext context) {
    return _ScrollPad(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepLabel('Your ideal\npartner.'),
        const _SubLabel('Be honest about what matters. This helps us filter smartly.'),

        const _SectionTitle('I\'M INTERESTED IN'),
        _PillGroup(
          options: ['Men', 'Women', 'Everyone', 'Non-binary people'],
          selected: prefGender,
          onSelect: onGender,
        ),

        const _SectionTitle('AGE RANGE'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${ageRange.start.round()} – ${ageRange.end.round()} years',
                    style: GoogleFonts.dmSans(
                      fontSize: 15, fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              RangeSlider(
                values: ageRange,
                min: 18, max: 55,
                divisions: 37,
                activeColor: AppColors.primary,
                inactiveColor: AppColors.divider,
                onChanged: onAgeRange,
              ),
            ],
          ),
        ),

        const _SectionTitle('MAXIMUM DISTANCE'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    maxDistance >= 500
                        ? 'No limit'
                        : '${maxDistance.round()} km',
                    style: GoogleFonts.dmSans(
                      fontSize: 15, fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: maxDistance,
                min: 10, max: 500,
                divisions: 49,
                activeColor: AppColors.primary,
                inactiveColor: AppColors.divider,
                onChanged: onDistance,
              ),
            ],
          ),
        ),

        const _SectionTitle('MY DEALBREAKERS'),
        _ChipGrid(
          options: _dealbreakersOptions,
          selected: dealbreakers,
          onToggle: onDealbreaker,
        ),

        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.05),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: AppColors.primary.withOpacity(0.15)),
          ),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome_rounded,
                  size: 22, color: AppColors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'You\'re all set! Our AI will now curate your first 5 matches using everything you\'ve told us.',
                  style: GoogleFonts.dmSans(
                    fontSize: 13, color: AppColors.primary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ));
  }
}

// ─── Scroll padding wrapper ───────────────────────────────────────────────────
class _ScrollPad extends StatelessWidget {
  final Widget child;
  const _ScrollPad({required this.child});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: child,
    );
  }
}
