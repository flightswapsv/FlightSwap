import re

with open('lib/features/flight/view/flight_screen.dart', 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Revert alignment objects
content = content.replace("AlignmentDirectional(-0.56, 0.06)", "Alignment(-0.56, 0.06)")
content = content.replace("AlignmentDirectional(0.56, 0.06)", "Alignment(0.56, 0.06)")
content = content.replace("AlignmentDirectional(0.72, -0.08)", "Alignment(0.72, -0.08)")
content = content.replace("AlignmentDirectional(0, -0.08)", "Alignment(0, -0.08)")
content = content.replace("AlignmentGeometry alignment = const AlignmentDirectional(0, -0.08)", "Alignment alignment = const Alignment(0, -0.08)")
content = content.replace("final AlignmentGeometry alignment;", "final Alignment alignment;")

# 2. Revert Positioned.directional back to Positioned
positioned_directional = """                Positioned.directional(
                  textDirection: Directionality.of(context),
                  top: -17,
                  start: -18,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),"""
                    
positioned_standard = """                Positioned(
                  top: -17,
                  left: -18,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),"""

content = content.replace(positioned_directional, positioned_standard)

# 3. Fix the checkbox margin
margin_right = """                                          margin: const EdgeInsets.only(
                                            right: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.white,
                                            ),"""

margin_horizontal = """                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: Colors.white,
                                            ),"""

content = content.replace(margin_right, margin_horizontal)

with open('lib/features/flight/view/flight_screen.dart', 'w', encoding='utf-8') as f:
    f.write(content)

print("Done replacing.")
