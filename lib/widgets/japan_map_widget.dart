import 'package:flutter/material.dart';

class JapanMapWidget extends StatelessWidget {
  final String? selectedPref;
  final Function(String pref) onPrefSelected;

  const JapanMapWidget({
    super.key,
    required this.selectedPref,
    required this.onPrefSelected,
  });

  Widget _buildPrefBtn(String name, {Color? color}) {
    final isSelected = selectedPref == name;
    final baseColor = color ?? Colors.teal.shade50;

    return InkWell(
      onTap: () => onPrefSelected(name),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          color: isSelected ? Colors.teal : baseColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? Colors.teal.shade800 : Colors.teal.shade200,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.teal.withOpacity(0.4),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          name.replaceAll('県', '').replaceAll('府', '').replaceAll('東京都', '東京'),
          style: TextStyle(
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '🗾 日本地図から選択',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              Text(
                'タップして市区町村を選択',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 8列グリッド。固定縦横比を外し、childAspectRatio でボタンの厚みを調整
          GridView.count(
            crossAxisCount: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.15, // ボタンの高さと幅の比率を調整
            children: [
              // Row 1: 北海道
              const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), _buildPrefBtn('北海道', color: Colors.blue.shade50), const SizedBox(),
              // Row 2: 東北北
              const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), _buildPrefBtn('青森県'), const SizedBox(), const SizedBox(),
              // Row 3: 東北中
              const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), _buildPrefBtn('秋田県'), _buildPrefBtn('岩手県'), const SizedBox(),
              // Row 4: 東北南
              const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), _buildPrefBtn('山形県'), _buildPrefBtn('宮城県'), const SizedBox(),
              // Row 5: 北陸・関東北
              const SizedBox(), const SizedBox(), const SizedBox(), _buildPrefBtn('石川県'), _buildPrefBtn('新潟県'), _buildPrefBtn('福島県'), const SizedBox(), const SizedBox(),
              // Row 6: 中部・関東
              const SizedBox(), const SizedBox(), _buildPrefBtn('福井県'), _buildPrefBtn('富山県'), _buildPrefBtn('長野県'), _buildPrefBtn('群馬県'), _buildPrefBtn('栃木県'), _buildPrefBtn('茨城県'),
              // Row 7: 中国北・近畿北・東海北
              _buildPrefBtn('山口県'), _buildPrefBtn('島根県'), _buildPrefBtn('鳥取県'), _buildPrefBtn('兵庫県'), _buildPrefBtn('京都府'), _buildPrefBtn('滋賀県'), _buildPrefBtn('岐阜県'), _buildPrefBtn('山梨県'),
              // Row 8: 中国南・近畿中・東海・東京
              const SizedBox(), _buildPrefBtn('広島県'), _buildPrefBtn('岡山県'), _buildPrefBtn('大阪府'), _buildPrefBtn('奈良県'), _buildPrefBtn('愛知県'), _buildPrefBtn('静岡県'), _buildPrefBtn('東京都'),
              // Row 9: 九州北・近畿南・関東南
              _buildPrefBtn('佐賀県'), _buildPrefBtn('福岡県'), const SizedBox(), _buildPrefBtn('和歌山県'), _buildPrefBtn('三重県'), const SizedBox(), _buildPrefBtn('神奈川県'), _buildPrefBtn('千葉県'),
              // Row 10: 九州中・四国北
              _buildPrefBtn('長崎県'), _buildPrefBtn('熊本県'), _buildPrefBtn('大分県'), _buildPrefBtn('愛媛県'), _buildPrefBtn('香川県'), const SizedBox(), const SizedBox(), const SizedBox(),
              // Row 11: 九州南・四国南
              const SizedBox(), _buildPrefBtn('鹿児島県'), _buildPrefBtn('宮崎県'), _buildPrefBtn('高知県'), _buildPrefBtn('徳島県'), const SizedBox(), const SizedBox(), const SizedBox(),
              // Row 12: 沖縄
              _buildPrefBtn('沖縄県', color: Colors.orange.shade50), const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(), const SizedBox(),
            ],
          ),
        ],
      ),
    );
  }
}