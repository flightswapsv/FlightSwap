import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/starry_background.dart';

class MatchingResultsScreen extends StatefulWidget {
  const MatchingResultsScreen({super.key});

  @override
  State<MatchingResultsScreen> createState() => _MatchingResultsScreenState();
}

class _MatchingResultsScreenState extends State<MatchingResultsScreen> {
  int? _openedIndex;

  final List<Map<String, dynamic>> _items = [
    {
      'type': 'offer',
      'airport': 'RUH',
      'layover': '150H',
      'border': const Color(0xFFFF8A1F),
      'detail': {
        'reportTime': '',
        'offer': {'title': 'RUH', 'sub': '', 'extra': 'Layover : 150H'},
        'ask': {'title': 'RUH', 'sub': '', 'extra': 'Layover : 150H'},
        'details': 'Offer layover window available for swap.',
      },
    },
    {
      'type': 'match',
      'cardId': '545317',
      'percent': 80,
      'border': const Color(0xFF2F6FD8),
      'detail': {
        'reportTime': '19:50',
        'offer': {'title': 'RUH', 'sub': '1.Mar', 'extra': 'Layover 15:50'},
        'ask': {
          'title': 'RUH',
          'sub': 'Mar',
          'extra': 'Day : 21 / 22 / 23 +',
          'extra2': 'Layover 15:50 -> 50:00',
        },
        'details':
            'Route: JED → LHR\nFlight type: CO\nLegs: 2\nAdditional details: None',
      },
    },
    {
      'type': 'offer',
      'airport': 'RUH',
      'layover': '150H',
      'border': const Color(0xFF2F6FD8),
      'detail': {
        'reportTime': '',
        'offer': {'title': 'RUH', 'sub': '', 'extra': 'Layover : 150H'},
        'ask': {'title': 'RUH', 'sub': '', 'extra': 'Layover : 150H'},
        'details': 'Alternative offer layover.',
      },
    },
    {
      'type': 'match',
      'cardId': '545317',
      'percent': 80,
      'border': const Color(0xFF2F6FD8),
      'detail': {
        'reportTime': '',
        'offer': {'title': 'Dayoff', 'sub': 'Oct', 'extra': 'Day : 21 / 22 / 23 +'},
        'ask': {'title': 'Dayoff', 'sub': 'Jan', 'extra': 'Day : 21 / 22 / 23 +'},
        'details': 'Vacation swap preferred',
      },
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: StarryBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () {
                      if (_openedIndex != null) {
                        setState(() => _openedIndex = null);
                      } else {
                        context.pop();
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.white24, width: 1.2),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.arrow_back_ios_new,
                            color: Colors.white,
                            size: 14,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Back',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _openedIndex == null
                    ? _buildCompactList()
                    : _buildOpenedDetail(_items[_openedIndex!]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactList() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: _items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = _items[index];
        final isOffer = item['type'] == 'offer';
        final border = item['border'] as Color;

        return Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF020914).withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border.withValues(alpha: 0.85), width: 1.1),
            boxShadow: [
              BoxShadow(
                color: border.withValues(alpha: 0.25),
                blurRadius: 8,
                spreadRadius: 0.5,
              ),
            ],
          ),
          child: Row(
            children: [
              Text(
                isOffer ? 'Offer' : 'Match',
                style: const TextStyle(
                  color: Color(0xFF00C4FF),
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 10),
              Container(width: 1, height: 18, color: Colors.white24),
              const SizedBox(width: 10),
              Expanded(
                child: isOffer
                    ? Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${item['airport']}   ',
                              style: const TextStyle(
                                color: Color(0xFF00C4FF),
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                            const TextSpan(
                              text: 'Layover : ',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                            TextSpan(
                              text: '${item['layover']}',
                              style: const TextStyle(
                                color: Color(0xFFFF8A1F),
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Card id : ${item['cardId']}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(
                              text: '   |   ',
                              style: TextStyle(color: Colors.white38),
                            ),
                            TextSpan(
                              text: '${item['percent']}%',
                              style: const TextStyle(
                                color: Color(0xFF00FF00),
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              SizedBox(
                height: 30,
                child: ElevatedButton(
                  onPressed: () => setState(() => _openedIndex = index),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C4FF),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Show',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOpenedDetail(Map<String, dynamic> item) {
    final detail = Map<String, dynamic>.from(item['detail'] as Map);
    final offer = Map<String, dynamic>.from(detail['offer'] as Map);
    final ask = Map<String, dynamic>.from(detail['ask'] as Map);
    final percent = item['percent'] as int? ?? 80;
    final border = item['border'] as Color;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF020914).withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border.withValues(alpha: 0.85)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if ((detail['reportTime'] as String?)?.isNotEmpty == true)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                  child: Text(
                    'Report Time: ${detail['reportTime']}',
                    style: const TextStyle(
                      color: Color(0xFF00C4FF),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _infoBlock(
                        offer['title']?.toString() ?? '',
                        offer['sub']?.toString() ?? '',
                        offer['extra']?.toString() ?? '',
                      ),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'For',
                          style: TextStyle(
                            color: Color(0xFFFF8A1F),
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: _infoBlock(
                        ask['title']?.toString() ?? '',
                        ask['sub']?.toString() ?? '',
                        [
                          ask['extra']?.toString() ?? '',
                          ask['extra2']?.toString() ?? '',
                        ].where((e) => e.isNotEmpty).join('\n'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      children: [
                        Text(
                          '$percent%',
                          style: TextStyle(
                            color: percent >= 80
                                ? const Color(0xFF00FF00)
                                : const Color(0xFFFF8A1F),
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                        const Text(
                          'Matching',
                          style: TextStyle(
                            color: Color(0xFF00C4FF),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.white24),
                ),
                child: Text(
                  detail['details']?.toString() ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.cloud_upload_outlined,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Image',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8A1F),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.chat_bubble_outline,
                        size: 16,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Contact',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F6FD8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoBlock(String title, String sub, String extra) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF00C4FF),
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
          textAlign: TextAlign.center,
        ),
        if (sub.isNotEmpty)
          Text(
            sub,
            style: const TextStyle(
              color: Color(0xFFFF8A1F),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        if (extra.isNotEmpty)
          Text(
            extra,
            style: const TextStyle(
              color: Color(0xFFFF8A1F),
              fontSize: 10,
              height: 1.25,
            ),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
