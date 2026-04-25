import 'package:flutter/material.dart';

class MarketHeaderWidget extends StatelessWidget {
  final double sensexValue;
  final double sensexChange;
  final double sensexChangePercent;
  final double niftyValue;
  final double niftyChange;
  final double niftyChangePercent;
  final double bankNiftyValue;
  final double bankNiftyChange;
  final double bankNiftyChangePercent;

  const MarketHeaderWidget({
    Key? key,
    required this.sensexValue,
    required this.sensexChange,
    required this.sensexChangePercent,
    required this.niftyValue,
    required this.niftyChange,
    required this.niftyChangePercent,
    required this.bankNiftyValue,
    required this.bankNiftyChange,
    required this.bankNiftyChangePercent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSensexCard(),
          ),
          Container(
            width: 1,
            height: 40,
            color: Colors.grey.shade300,
            margin: const EdgeInsets.symmetric(horizontal: 12),
          ),
          Expanded(
            child: _buildNiftyCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildSensexCard() {
    final isPositive = sensexChange >= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Flexible(
              child: Text(
                'SENSEX',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            const Flexible(
              child: Text(
                '18TH SEP',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(3),
              ),
              child: const Text(
                'BSE',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              sensexValue.toStringAsFixed(2),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Text(
              '${isPositive ? '+' : ''}${sensexChange.toStringAsFixed(2)} (${sensexChangePercent.toStringAsFixed(2)}%)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isPositive ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNiftyCard() {
    final isPositive = niftyChange >= 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Flexible(
              child: Text(
                'NIFTY',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 4),
            const Flexible(
              child: Text(
                'BANK',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              niftyValue.toStringAsFixed(2),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Text(
              '${isPositive ? '+' : ''}${niftyChange.toStringAsFixed(2)} (${niftyChangePercent.toStringAsFixed(2)}%)',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: isPositive ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }
}