import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'screens/plan_result_screen.dart';
import 'widgets/city_selector_sheet.dart';
import 'widgets/japan_map_widget.dart';

void main() {
  runApp(const TravelAiApp());
}

class TravelAiApp extends StatelessWidget {
  const TravelAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel AI Planner',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      ),
      home: const TravelInputScreen(),
    );
  }
}

class TravelInputScreen extends StatefulWidget {
  const TravelInputScreen({super.key});

  @override
  State<TravelInputScreen> createState() => _TravelInputScreenState();
}

class _TravelInputScreenState extends State<TravelInputScreen> {
  String? _selectedPref;
  String? _selectedCity;

  // フォーム用ステート
  final TextEditingController _departureController = TextEditingController();
  final TextEditingController _stationController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  String _transportation = '指定なし';
  final List<String> _selectedPurposes = [];
  bool _isLoading = false;

  final List<String> _transportOptions = ['指定なし', '車・レンタカー', '電車', '飛行機', '高速バス'];
  final List<String> _purposeOptions = ['観光', '食事・グルメ', '温泉・リフレッシュ', '自然・アクティビティ', 'アート・歴史', '買い物'];

  void _openCitySelector(String pref) {
    setState(() => _selectedPref = pref);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CitySelectorSheet(
        selectedPref: pref,
        onCitySelected: (city) {
          setState(() => _selectedCity = city);
        },
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _startDate != null && _endDate != null
          ? DateTimeRange(start: _startDate!, end: _endDate!)
          : null,
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
    }
  }

  Future<void> _submitPlan() async {
    if (_selectedPref == null || _selectedCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('日本地図から都道府県と目的地を選択してください')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final formatter = DateFormat('yyyy-MM-dd');
    final payload = {
      'destination_pref': _selectedPref,
      'destination_city': _selectedCity,
      'departure_location': _departureController.text.trim().isEmpty ? null : _departureController.text.trim(),
      'transportation': _transportation,
      'departure_station': _transportation == '電車' && _stationController.text.trim().isNotEmpty
          ? _stationController.text.trim()
          : null,
      'start_date': _startDate != null ? formatter.format(_startDate!) : null,
      'end_date': _endDate != null ? formatter.format(_endDate!) : null,
      'purposes': _selectedPurposes,
      'budget': _budgetController.text.trim().isEmpty ? null : _budgetController.text.trim(),
      'notes': _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    };

    try {
      // iOS Simulator からローカル FastAPI (ポート10000) へ接続
      final response = await http.post(
        Uri.parse('http://127.0.0.1:10000/generate-travel-plan'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PlanResultScreen(planData: data)),
        );
      } else {
        throw Exception('サーバーエラー: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('プラン生成に失敗しました: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy/MM/dd');

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI旅行プランナー', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 目的地表示カード
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.teal.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.teal, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('設定された目的地', style: TextStyle(fontSize: 12, color: Colors.teal)),
                            Text(
                              _selectedCity != null
                                  ? '$_selectedPref $_selectedCity'
                                  : '地図から目的地を選択してください',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: _selectedCity != null ? Colors.black87 : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // 日本地図ウィジェット
                JapanMapWidget(
                  selectedPref: _selectedPref,
                  onPrefSelected: _openCitySelector,
                ),
                const SizedBox(height: 24),

                const Text('📋 条件設定', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),

                // 出発地
                TextField(
                  controller: _departureController,
                  decoration: InputDecoration(
                    labelText: '出発地（任意）',
                    hintText: '例: 新宿駅、羽田空港、名古屋市など',
                    prefixIcon: const Icon(Icons.flight_takeoff),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                // 日程選択
                InkWell(
                  onTap: _pickDateRange,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.date_range, color: Colors.teal),
                        const SizedBox(width: 12),
                        Text(
                          _startDate != null && _endDate != null
                              ? '${dateFormat.format(_startDate!)} 〜 ${dateFormat.format(_endDate!)}'
                              : '日程を選択（未定の場合は空白でOK）',
                          style: TextStyle(
                            fontSize: 15,
                            color: _startDate != null ? Colors.black87 : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 移動手段
                DropdownButtonFormField<String>(
                  value: _transportation,
                  decoration: InputDecoration(
                    labelText: '主な移動手段',
                    prefixIcon: const Icon(Icons.directions_car),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: _transportOptions.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _transportation = val);
                  },
                ),
                if (_transportation == '電車') ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _stationController,
                    decoration: InputDecoration(
                      labelText: '出発駅・乗車駅（任意）',
                      hintText: '例: 東京駅、新宿駅など',
                      prefixIcon: const Icon(Icons.train),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
                const SizedBox(height: 20),

                // 旅行目的（チェックボックス）
                const Text('主な旅行目的（複数選択可 / 空白なら自動推薦）', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _purposeOptions.map((purpose) {
                    final isChecked = _selectedPurposes.contains(purpose);
                    return FilterChip(
                      label: Text(purpose),
                      selected: isChecked,
                      selectedColor: Colors.teal.shade100,
                      checkmarkColor: Colors.teal.shade900,
                      labelStyle: TextStyle(
                        color: isChecked ? Colors.teal.shade900 : Colors.black87,
                        fontWeight: isChecked ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedPurposes.add(purpose);
                          } else {
                            _selectedPurposes.remove(purpose);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                // 予算目安
                TextField(
                  controller: _budgetController,
                  decoration: InputDecoration(
                    labelText: '予算目安（任意）',
                    hintText: '例: 1人3万円以内、少し贅沢に、等',
                    prefixIcon: const Icon(Icons.attach_money),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),

                // 備考
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: '特記事項・こだわり（任意）',
                    hintText: '例: 子連れ、雨天でも楽しめる場所、蕎麦を食べたい等',
                    prefixIcon: const Icon(Icons.note_alt_outlined),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),

                // 送信ボタン
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 2,
                    ),
                    onPressed: _isLoading ? null : _submitPlan,
                    child: const Text(
                      'AI旅行プランを生成する ✨',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
          if (_isLoading)
            Container(
              color: Colors.black38,
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('AIが最適なプランを考案中...', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}