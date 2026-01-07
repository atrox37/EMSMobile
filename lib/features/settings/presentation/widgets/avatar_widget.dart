import 'package:flutter/material.dart';

// 头像组件
//
// 根据用户名生成首字母头像（名+姓，有空格分隔）
// 面向国外用户，名和姓会有空格
class AvatarWidget extends StatelessWidget {
  const AvatarWidget({
    super.key,
    required this.userName,
    this.size = 60,
  });

  final String userName;
  final double size;

  // 从用户名提取首字母
  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    
    // 按空格分割，取第一个和最后一个单词的首字母
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      // 有空格：取第一个单词的首字母和最后一个单词的首字母
      final first = parts.first.isNotEmpty ? parts.first[0].toUpperCase() : '';
      final last = parts.last.isNotEmpty ? parts.last[0].toUpperCase() : '';
      return '$first$last';
    } else if (parts.isNotEmpty && parts.first.isNotEmpty) {
      // 没有空格：取前两个字符（如果只有一个字符，重复一次）
      final first = parts.first[0].toUpperCase();
      if (parts.first.length > 1) {
        return '$first${parts.first[1].toUpperCase()}';
      }
      return '$first$first';
    }
    
    return 'U';
  }

  // 根据用户名生成背景色
  Color _getBackgroundColor(String name) {
    if (name.isEmpty) return Colors.grey;
    
    // 使用用户名哈希值生成颜色
    int hash = 0;
    for (int i = 0; i < name.length; i++) {
      hash = name.codeUnitAt(i) + ((hash << 5) - hash);
    }
    
    // 生成主题色范围内的颜色（深蓝到橙色之间）
    final hue = (hash.abs() % 360).toDouble();
    return HSLColor.fromAHSL(1.0, hue, 0.6, 0.5).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final initials = _getInitials(userName);
    final backgroundColor = _getBackgroundColor(userName);
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: backgroundColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

