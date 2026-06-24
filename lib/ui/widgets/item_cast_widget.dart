import 'package:flutter/material.dart';

import '../../models/cast_model.dart';
import '../utils/constants.dart';

class ItemCastWidget extends StatelessWidget {
  final CastModel cast;

  const ItemCastWidget({
    super.key,
    required this.cast,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 108,
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [
                  Color(0xffFACC15),
                  Color(0xff7C4DFF),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipOval(
              child: cast.profilePath.isNotEmpty
                  ? Image.network(
                '${Constants.imagePath}${cast.profilePath}',
                width: 76,
                height: 76,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _personError();
                },
              )
                  : _personError(),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            cast.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            cast.character,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 11.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _personError() {
    return Container(
      color: const Color(0xff1F2937),
      child: const Icon(
        Icons.person_rounded,
        color: Color(0xffFACC15),
        size: 36,
      ),
    );
  }
}