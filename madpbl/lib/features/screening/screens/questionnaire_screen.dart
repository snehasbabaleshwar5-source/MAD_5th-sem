import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/child_model.dart';
import '../../../models/screening_model.dart';
import '../../../shared/widgets/sahara_button.dart';
import '../../../shared/widgets/sahara_card.dart';
import 'screening_result_screen.dart';

class QuestionnaireScreen extends StatefulWidget {
  final ChildModel child;

  const QuestionnaireScreen({super.key, required this.child});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  int _currentIndex = 0;
  bool _isHindi = false;
  final Map<int, int> _responses = {};
  bool _isAnalyzing = false;

  late final List<ScreeningQuestion> _questions;

  @override
  void initState() {
    super.initState();
    _initQuestions();
  }

  void _initQuestions() {
    _questions = [
      ScreeningQuestion(
        id: 0,
        domain: 'Emotional (भावना)',
        questionEn: 'How often do you feel sad, down, or feel like crying alone?',
        questionHi: 'आप कितनी बार उदास, परेशान या अकेले रोने का मन करते हैं?',
        options: [
          const ScreeningOption(labelEn: 'Hardly ever / Never', labelHi: 'कभी नहीं', score: 0, emoji: '😊'),
          const ScreeningOption(labelEn: 'Sometimes', labelHi: 'कभी-कभी', score: 1, emoji: '😐'),
          const ScreeningOption(labelEn: 'A whole lot / Often', labelHi: 'अक्सर / बहुत बार', score: 2, emoji: '😢'),
        ],
      ),
      ScreeningQuestion(
        id: 1,
        domain: 'Stress & Anxiety (चिंता)',
        questionEn: 'Do you feel scared, tense, or get butterflies in your tummy about things?',
        questionHi: 'क्या आपको अक्सर किसी बात का डर लगता है या घबराहट महसूस होती है?',
        options: [
          const ScreeningOption(labelEn: 'Hardly ever', labelHi: 'कभी नहीं', score: 0, emoji: '🌟'),
          const ScreeningOption(labelEn: 'Sometimes', labelHi: 'कभी-कभी', score: 1, emoji: '⚡'),
          const ScreeningOption(labelEn: 'Almost every day', labelHi: 'लगभग हर दिन', score: 2, emoji: '😰'),
        ],
      ),
      ScreeningQuestion(
        id: 2,
        domain: 'Sleep & Nightmares (नींद)',
        questionEn: 'Is it hard for you to fall asleep, or do you have frightening nightmares?',
        questionHi: 'क्या आपको सोने में परेशानी होती है या डरावने सपने आते हैं?',
        options: [
          const ScreeningOption(labelEn: 'I sleep fine', labelHi: 'अच्छी नींद आती है', score: 0, emoji: '😴'),
          const ScreeningOption(labelEn: 'Sometimes', labelHi: 'कभी-कभी', score: 1, emoji: '🌙'),
          const ScreeningOption(labelEn: 'Very often / Nightmares', labelHi: 'बहुत बार / बुरे सपने', score: 2, emoji: '🌩️'),
        ],
      ),
      ScreeningQuestion(
        id: 3,
        domain: 'Anger & Frustration (गुस्सा)',
        questionEn: 'Do you feel super angry or feel like yelling, breaking things, or stomping?',
        questionHi: 'क्या आपको बहुत गुस्सा आता है या चिल्लाने/चीजें फेंकने का मन करता है?',
        options: [
          const ScreeningOption(labelEn: 'Rarely / Never', labelHi: 'शायद ही कभी', score: 0, emoji: '🌿'),
          const ScreeningOption(labelEn: 'Sometimes', labelHi: 'कभी-कभी', score: 1, emoji: '💥'),
          const ScreeningOption(labelEn: 'A lot of times', labelHi: 'बहुत बार', score: 2, emoji: '😡'),
        ],
      ),
      ScreeningQuestion(
        id: 4,
        domain: 'Attention & Restlessness (एकाग्रता)',
        questionEn: 'Is it hard to sit still, rest, or keep your focus when listening to instructions?',
        questionHi: 'क्या आपके लिए एक जगह बैठना या ध्यान लगाना मुश्किल होता है?',
        options: [
          const ScreeningOption(labelEn: 'Easy for me', labelHi: 'आसान है', score: 0, emoji: '🎯'),
          const ScreeningOption(labelEn: 'A little tricky', labelHi: 'थोड़ा मुश्किल', score: 1, emoji: '🌀'),
          const ScreeningOption(labelEn: 'Very hard to focus', labelHi: 'बहुत कठिन', score: 2, emoji: '🌪️'),
        ],
      ),
      ScreeningQuestion(
        id: 5,
        domain: 'Loneliness (अकेलापन)',
        questionEn: 'Do you feel like nobody cares, or that nobody understands what you go through?',
        questionHi: 'क्या आपको लगता है कि कोई आपकी परवाह नहीं करता या आपको नहीं समझता?',
        options: [
          const ScreeningOption(labelEn: 'I feel cared for', labelHi: 'मुझे प्यार मिलता है', score: 0, emoji: '💛'),
          const ScreeningOption(labelEn: 'Sometimes', labelHi: 'कभी-कभी', score: 1, emoji: '🌧️'),
          const ScreeningOption(labelEn: 'Most of the time', labelHi: 'अक्सर ऐसा लगता है', score: 2, emoji: '💔'),
        ],
      ),
      ScreeningQuestion(
        id: 6,
        domain: 'Hope & Resiliency (उम्मीद)',
        questionEn: 'Do you still enjoy playing games, drawing, or spending time with friends?',
        questionHi: 'क्या आपको खेल खेलने, चित्र बनाने या दोस्तों के साथ समय बिताने में मज़ा आता है?',
        options: [
          const ScreeningOption(labelEn: 'Yes! Love playing', labelHi: 'हाँ! बहुत मज़ा आता है', score: 0, emoji: '🎨'),
          const ScreeningOption(labelEn: 'A little bit', labelHi: 'थोड़ा बहुत', score: 1, emoji: '🧸'),
          const ScreeningOption(labelEn: 'Not at all / Never', labelHi: 'बिल्कुल नहीं', score: 2, emoji: '☁️'),
        ],
      ),
      ScreeningQuestion(
        id: 7,
        domain: 'Somatic Symptoms (शारीरिक तनाव)',
        questionEn: 'Do you often get headaches, stomach aches, or feel weak when worried?',
        questionHi: 'क्या चिंता के समय आपके सिर या पेट में दर्द होता है?',
        options: [
          const ScreeningOption(labelEn: 'Rarely / Never', labelHi: 'शायद ही कभी', score: 0, emoji: '💪'),
          const ScreeningOption(labelEn: 'Sometimes', labelHi: 'कभी-कभी', score: 1, emoji: '🤕'),
          const ScreeningOption(labelEn: 'Very frequently', labelHi: 'बहुत बार', score: 2, emoji: '🤒'),
        ],
      ),
      ScreeningQuestion(
        id: 8,
        domain: 'Trauma & Bad Memories (बीती बातें)',
        questionEn: 'Do scary memories from the past pop into your mind and make your heart race?',
        questionHi: 'क्या पुरानी डरावनी बातें याद आकर आपका दिल तेजी से धड़कने लगता है?',
        options: [
          const ScreeningOption(labelEn: 'Hardly ever', labelHi: 'कभी नहीं', score: 0, emoji: '🕊️'),
          const ScreeningOption(labelEn: 'Sometimes', labelHi: 'कभी-कभी', score: 1, emoji: '💭'),
          const ScreeningOption(labelEn: 'Very often', labelHi: 'बहुत बार', score: 2, emoji: '⚡'),
        ],
      ),
      ScreeningQuestion(
        id: 9,
        domain: 'Future Outlook (भविष्य)',
        questionEn: 'Do you feel hopeless or worried about what will happen tomorrow?',
        questionHi: 'क्या आपको कल के बारे में निराशा या बहुत चिंता महसूस होती है?',
        options: [
          const ScreeningOption(labelEn: 'I have hope', labelHi: 'उम्मीद है', score: 0, emoji: '🌈'),
          const ScreeningOption(labelEn: 'Sometimes worried', labelHi: 'कभी-कभी चिंता', score: 1, emoji: '⛅'),
          const ScreeningOption(labelEn: 'Always afraid', labelHi: 'हमेशा डर लगता है', score: 2, emoji: '🌑'),
        ],
      ),
      ScreeningQuestion(
        id: 10,
        domain: 'Safety & Trust (सुरक्षा)',
        questionEn: 'Do you feel safe where you are living right now?',
        questionHi: 'क्या आप अभी जहाँ रह रहे हैं, वहाँ खुद को सुरक्षित महसूस करते हैं?',
        options: [
          const ScreeningOption(labelEn: 'Yes, feel safe', labelHi: 'हाँ, सुरक्षित हूँ', score: 0, emoji: '🏡'),
          const ScreeningOption(labelEn: 'Unsure / A bit scared', labelHi: 'पक्का नहीं पता', score: 1, emoji: '❓'),
          const ScreeningOption(labelEn: 'No, feel unsafe', labelHi: 'नहीं, डर लगता है', score: 2, emoji: '🚨'),
        ],
      ),
    ];
  }

  void _onSelectOption(int score) {
    setState(() {
      _responses[_currentIndex] = score;
    });

    if (_currentIndex < _questions.length - 1) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) {
          setState(() {
            _currentIndex++;
          });
        }
      });
    }
  }

  void _finishAndAnalyze() {
    setState(() => _isAnalyzing = true);

    // Calculate Scores & Domain Breakdown
    int totalScore = 0;
    final domainScores = <String, int>{};

    for (int i = 0; i < _questions.length; i++) {
      final score = _responses[i] ?? 0;
      totalScore += score;

      final domainName = _questions[i].domain.split(' ')[0];
      domainScores[domainName] = (domainScores[domainName] ?? 0) + score;
    }

    // Risk Classification per Methodology Flowchart
    String riskLevel = 'low';
    String recommendedAction = '';
    String aiSummary = '';

    if (totalScore >= 14) {
      riskLevel = 'high';
      recommendedAction = 'Immediate Support: Alert counsellor/NGO, emergency helpline, safeguarding protocol';
      aiSummary =
          'Critical psychological vulnerability detected. Significant elevation across Trauma, Emotional Distress, and Anxiety domains. Requires immediate crisis escalation and clinical intervention.';
    } else if (totalScore >= 7) {
      riskLevel = 'moderate';
      recommendedAction = 'Refer to Counsellor: Notify counsellor, schedule session, connect with mental health professional';
      aiSummary =
          'Moderate emotional distress and intermittent anxiety noted. Recommend bi-weekly counselling sessions, shelter art therapy, and monitoring.';
    } else {
      riskLevel = 'low';
      recommendedAction = 'Provide Emotional Support (AI Chatbot): Coping activities, breathing, journaling, communication with trusted adults';
      aiSummary =
          'Child exhibits healthy adaptive responses and emotional resilience. Supportive conversational check-ins and creative activities recommended.';
    }

    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() => _isAnalyzing = false);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ScreeningResultScreen(
              child: widget.child,
              totalScore: totalScore,
              riskLevel: riskLevel,
              domainScores: domainScores,
              aiSummary: aiSummary,
              recommendedAction: recommendedAction,
              responses: _responses,
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentQ = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;
    final selectedScore = _responses[_currentIndex];
    final allAnswered = _responses.length == _questions.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Screening: ${widget.child.alias}'),
        elevation: 0,
        actions: [
          // Language Switcher (EN / HI)
          TextButton.icon(
            onPressed: () => setState(() => _isHindi = !_isHindi),
            icon: const Icon(Icons.language_rounded, size: 18, color: Colors.white),
            label: Text(
              _isHindi ? 'English' : 'हिंदी',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: _isAnalyzing
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    CircularProgressIndicator(color: AppColors.primaryTeal),
                    SizedBox(height: 16),
                    Text(
                      'AI Analyzing Psychological Responses...',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Calculating multi-domain triage scores & risk level...',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Progress & Question Counter
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Question ${_currentIndex + 1} of ${_questions.length}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.navyDark),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryIndigo.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            currentQ.domain,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.secondaryIndigo),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: AppColors.divider,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Question Card
                    Expanded(
                      child: SaharaCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Audio Readout Icon helper
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: AppColors.tealSubtle,
                                  child: Text('${_currentIndex + 1}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaryTeal)),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.volume_up_rounded, color: AppColors.primaryTeal, size: 22),
                                  tooltip: 'Read question aloud',
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        duration: const Duration(seconds: 2),
                                        backgroundColor: AppColors.navyDark,
                                        content: Text('Reading aloud: ${_isHindi ? currentQ.questionHi : currentQ.questionEn}'),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),

                            // Question Text
                            Text(
                              _isHindi ? currentQ.questionHi : currentQ.questionEn,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.navyDark,
                                height: 1.35,
                              ),
                            ),
                            if (_isHindi) ...[
                              const SizedBox(height: 6),
                              Text(
                                currentQ.questionEn,
                                style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontStyle: FontStyle.italic),
                              ),
                            ],
                            const Spacer(),

                            // 3 Clinically Calibrated Response Option Cards
                            ...currentQ.options.map((opt) {
                              final isSelected = selectedScore == opt.score;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: InkWell(
                                  onTap: () => _onSelectOption(opt.score),
                                  borderRadius: BorderRadius.circular(14),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: isSelected ? AppColors.primaryTeal.withOpacity(0.12) : AppColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSelected ? AppColors.primaryTeal : AppColors.divider,
                                        width: isSelected ? 2.0 : 1.0,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Text(opt.emoji, style: const TextStyle(fontSize: 24)),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Text(
                                            _isHindi ? opt.labelHi : opt.labelEn,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                              color: isSelected ? AppColors.tealDark : AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(Icons.check_circle_rounded, color: AppColors.primaryTeal, size: 20),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                            const Spacer(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Navigation Footer
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (_currentIndex > 0)
                          OutlinedButton.icon(
                            icon: const Icon(Icons.arrow_back_rounded, size: 16),
                            label: const Text('Back'),
                            onPressed: () => setState(() => _currentIndex--),
                          )
                        else
                          const SizedBox.shrink(),

                        if (_currentIndex < _questions.length - 1)
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal),
                            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                            label: const Text('Next'),
                            onPressed: selectedScore != null ? () => setState(() => _currentIndex++) : null,
                          )
                        else
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondaryIndigo),
                            icon: const Icon(Icons.auto_awesome_rounded, size: 16),
                            label: const Text('Submit & Analyze'),
                            onPressed: allAnswered ? _finishAndAnalyze : null,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
