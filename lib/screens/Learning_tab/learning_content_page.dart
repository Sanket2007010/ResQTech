// import 'package:flutter/material.dart';
// import 'package:confetti/confetti.dart';
// import 'package:animated_text_kit/animated_text_kit.dart';

// class LearningContentPage extends StatefulWidget {
//   final List<Map<String, dynamic>> steps;
//   final Color moduleColor;
//   final String moduleName;

//   const LearningContentPage({
//     super.key,
//     required this.steps,
//     required this.moduleColor,
//     required this.moduleName,
//   });

//   @override
//   _LearningContentPageState createState() => _LearningContentPageState();
// }

// class _LearningContentPageState extends State<LearningContentPage> with SingleTickerProviderStateMixin {
//   int _currentStepIndex = 0;
//   late AnimationController _animationController;
//   late ConfettiController _confettiController;
//   bool _showCorrectAnswer = false;
//   int? _selectedAnswerIndex;
//   bool _isAnswerCorrect = false;
//   bool _isCelebrating = false;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: Duration(milliseconds: 600),
//     );
//     _confettiController = ConfettiController(duration: Duration(seconds: 3));
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     _confettiController.dispose();
//     super.dispose();
//   }

//   void _playCelebration() {
//     setState(() {
//       _isCelebrating = true;
//     });
//     _confettiController.play();
//     _animationController.forward().then((_) {
//       _animationController.reverse();
//       Future.delayed(Duration(seconds: 2), () {
//         setState(() {
//           _isCelebrating = false;
//         });
//       });
//     });
//   }

//   Widget _buildProgressIndicator() {
//     return Container(
//       margin: EdgeInsets.symmetric(vertical: 15),
//       child: Column(
//         children: [
//           Text(
//             'Adventure Progress!',
//             style: TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//           SizedBox(height: 8),
//           Stack(
//             children: [
//               Container(
//                 height: 12,
//                 decoration: BoxDecoration(
//                   color: Colors.white.withValues(alpha: 0.3),
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//               ),
//               AnimatedContainer(
//                 duration: Duration(milliseconds: 500),
//                 height: 12,
//                 width: (MediaQuery.of(context).size.width - 100) * ((_currentStepIndex + 1) / widget.steps.length),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [Colors.yellow, Colors.orange],
//                     begin: Alignment.centerLeft,
//                     end: Alignment.centerRight,
//                   ),
//                   borderRadius: BorderRadius.circular(10),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.orange.withValues(alpha: 0.5),
//                       blurRadius: 4,
//                       offset: Offset(0, 2),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: 5),
//           Text(
//             'Step ${_currentStepIndex + 1} of ${widget.steps.length}',
//             style: TextStyle(
//               fontSize: 12,
//               color: Colors.white.withValues(alpha: 0.9),
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInstructionStep(Map<String, dynamic> step) {
//     return Column(
//       children: [
//         Container(
//           margin: EdgeInsets.symmetric(horizontal: 10),
//           padding: EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(25),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withValues(alpha: 0.1),
//                 blurRadius: 15,
//                 offset: Offset(0, 5),
//               ),
//             ],
//             border: Border.all(
//               color: Color(0xFFE8F4FD),
//               width: 3,
//             ),
//           ),
//           child: Column(
//             children: [
//               _getStepIcon(step),
//               SizedBox(height: 15),
//               AnimatedTextKit(
//                 animatedTexts: [
//                   TypewriterAnimatedText(
//                     step['text'] ?? '',
//                     textStyle: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.w500,
//                       color: Color(0xFF2D3748),
//                       height: 1.5,
//                     ),
//                     textAlign: TextAlign.center,
//                     speed: Duration(milliseconds: 40),
//                   ),
//                 ],
//                 totalRepeatCount: 1,
//                 displayFullTextOnTap: true,
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: 25),
//         _buildInteractiveElement(step),
//       ],
//     );
//   }

//   Widget _getStepIcon(Map<String, dynamic> step) {
//     IconData icon;
//     Color color;
    
//     String text = (step['text'] ?? '').toLowerCase();
//     if (text.contains('drop')) {
//       icon = Icons.arrow_downward;
//       color = Colors.blue;
//     } else if (text.contains('cover')) {
//       icon = Icons.shield;
//       color = Colors.green;
//     } else if (text.contains('hold')) {
//       icon = Icons.accessibility;
//       color = Colors.orange;
//     } else if (text.contains('check') || text.contains('injuries')) {
//       icon = Icons.medical_services;
//       color = Colors.red;
//     } else if (text.contains('elevator') || text.contains('hazard')) {
//       icon = Icons.warning;
//       color = Colors.amber;
//     } else {
//       icon = Icons.lightbulb_outline;
//       color = Colors.purple;
//     }
    
//     return Container(
//       padding: EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.1),
//         shape: BoxShape.circle,
//         border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
//       ),
//       child: Icon(icon, color: color, size: 30),
//     );
//   }

//   Widget _buildInteractiveElement(Map<String, dynamic> step) {
//     // For earthquake module, add relevant interactive elements based on content
//     String text = (step['text'] ?? '').toLowerCase();
    
//     if (text.contains('drop')) {
//       return _buildPracticeBox('🔄 Practice dropping to the ground now!', 'Get on your hands and knees');
//     } else if (text.contains('cover')) {
//       return _buildPracticeBox('🛡️ Find a sturdy table nearby', 'Practice covering your head');
//     } else if (text.contains('hold')) {
//       return _buildPracticeBox('⏱️ Count to 60 slowly', 'Practice holding your position');
//     } else if (text.contains('check') || text.contains('injuries')) {
//       return _buildPracticeBox('🏥 Check yourself for pretend injuries', 'Look at your arms and legs');
//     }
    
//     return _buildDefaultTipBox();
//   }

//   Widget _buildPracticeBox(String title, String subtitle) {
//     return GestureDetector(
//       onTap: () {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Great practice! Keep it up! 🎉'),
//             backgroundColor: Colors.green,
//           ),
//         );
//       },
//       child: Container(
//         padding: EdgeInsets.all(15),
//         decoration: BoxDecoration(
//           color: Color(0xFFE8F5E8),
//           borderRadius: BorderRadius.circular(15),
//           border: Border.all(color: Colors.green.shade300, width: 2),
//         ),
//         child: Row(
//           children: [
//             Icon(Icons.emoji_objects, color: Colors.green, size: 24),
//             SizedBox(width: 10),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     title,
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.green.shade800,
//                     ),
//                   ),
//                   Text(
//                     subtitle,
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.green.shade600,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDefaultTipBox() {
//     return Container(
//       padding: EdgeInsets.all(15),
//       decoration: BoxDecoration(
//         color: Color(0xFFE3F2FD),
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: Colors.blue.shade100),
//       ),
//       child: Row(
//         children: [
//           Icon(Icons.emoji_objects, color: Colors.blue, size: 24),
//           SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               '💡 Remember: Safety first! Practice these steps with your family.',
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.blue.shade800,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildQuizStep(Map<String, dynamic> step) {
//     return Column(
//       children: [
//         Container(
//           padding: EdgeInsets.all(25),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [Color(0xFF6A89CC), Color(0xFF4A69BB)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//             borderRadius: BorderRadius.circular(25),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.blue.withValues(alpha: 0.3),
//                 blurRadius: 10,
//                 offset: Offset(0, 4),
//               ),
//             ],
//           ),
//           child: Column(
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.quiz, color: Colors.white, size: 28),
//                   SizedBox(width: 8),
//                   Text(
//                     'Quick Quiz!',
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 15),
//               Text(
//                 step['question'] ?? '',
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.white,
//                   height: 1.4,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//         SizedBox(height: 25),
        
//         ...List.generate(step['options'].length, (index) {
//           bool isSelected = _selectedAnswerIndex == index;
//           bool isCorrectAnswer = index == step['answer'];
//           bool showAnswer = _showCorrectAnswer && isCorrectAnswer;
          
//           return AnimatedContainer(
//             duration: Duration(milliseconds: 400),
//             margin: EdgeInsets.symmetric(vertical: 8),
//             child: Material(
//               borderRadius: BorderRadius.circular(20),
//               elevation: isSelected ? 6 : 2,
//               child: Container(
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                   color: showAnswer
//                       ? Colors.green.shade100
//                       : isSelected
//                           ? (_isAnswerCorrect ? Colors.green.shade50 : Colors.red.shade50)
//                           : Colors.white,
//                   border: Border.all(
//                     color: showAnswer
//                         ? Colors.green
//                         : isSelected
//                             ? (_isAnswerCorrect ? Colors.green : Colors.red)
//                             : Colors.grey.shade300,
//                     width: showAnswer || isSelected ? 3 : 2,
//                   ),
//                 ),
//                 child: ListTile(
//                   leading: Container(
//                     width: 36,
//                     height: 36,
//                     decoration: BoxDecoration(
//                       color: showAnswer
//                           ? Colors.green
//                           : isSelected
//                               ? (_isAnswerCorrect ? Colors.green : Colors.red)
//                               : Colors.blue.shade50,
//                       shape: BoxShape.circle,
//                       border: Border.all(
//                         color: showAnswer
//                             ? Colors.green
//                             : isSelected
//                                 ? (_isAnswerCorrect ? Colors.green : Colors.red)
//                                 : Colors.blue.shade300,
//                         width: 2,
//                       ),
//                     ),
//                     child: Center(
//                       child: Text(
//                         String.fromCharCode(65 + index),
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           color: showAnswer || (isSelected && _isAnswerCorrect)
//                               ? Colors.white
//                               : isSelected && !_isAnswerCorrect
//                                   ? Colors.white
//                                   : Colors.blue.shade700,
//                         ),
//                       ),
//                     ),
//                   ),
//                   title: Text(
//                     step['options'][index],
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w500,
//                       color: Colors.black87,
//                     ),
//                   ),
//                   trailing: showAnswer || (isSelected && _isAnswerCorrect)
//                       ? Icon(Icons.check_circle, color: Colors.green, size: 28)
//                       : isSelected && !_isAnswerCorrect
//                           ? Icon(Icons.cancel, color: Colors.red, size: 28)
//                           : null,
//                   onTap: _showCorrectAnswer ? null : () {
//                     _checkAnswer(index, step['answer']);
//                   },
//                 ),
//               ),
//             ),
//           );
//         }),
//       ],
//     );
//   }

//   void _checkAnswer(int selectedIndex, int correctIndex) {
//     setState(() {
//       _selectedAnswerIndex = selectedIndex;
//       _isAnswerCorrect = selectedIndex == correctIndex;
//       _showCorrectAnswer = true;
//     });

//     if (_isAnswerCorrect) {
//       _playCelebration();
//       Future.delayed(Duration(seconds: 2), () {
//         if (_currentStepIndex < widget.steps.length - 1) {
//           setState(() {
//             _currentStepIndex++;
//             _selectedAnswerIndex = null;
//             _showCorrectAnswer = false;
//             _isAnswerCorrect = false;
//           });
//         }
//       });
//     }
//   }

//   Widget _buildNavigationButtons() {
//     return Container(
//       padding: EdgeInsets.symmetric(vertical: 15, horizontal: 20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.1),
//             blurRadius: 15,
//             offset: Offset(0, -5),
//           ),
//         ],
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           if (_currentStepIndex > 0)
//             ElevatedButton.icon(
//               icon: Icon(Icons.arrow_back_rounded, size: 20),
//               label: Text('Back'),
//               onPressed: () {
//                 setState(() {
//                   _currentStepIndex--;
//                   _selectedAnswerIndex = null;
//                   _showCorrectAnswer = false;
//                   _isAnswerCorrect = false;
//                 });
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Color(0xFFF5F5F5),
//                 foregroundColor: Colors.grey.shade700,
//                 padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 elevation: 2,
//               ),
//             )
//           else
//             Container(width: 80),
          
//           ElevatedButton.icon(
//             icon: Icon(
//               _currentStepIndex < widget.steps.length - 1 
//                   ? Icons.arrow_forward_rounded 
//                   : Icons.celebration_rounded,
//               size: 20,
//             ),
//             label: Text(
//               _currentStepIndex < widget.steps.length - 1 
//                   ? 'Continue' 
//                   : 'Finish!',
//             ),
//             onPressed: () {
//               if (_currentStepIndex < widget.steps.length - 1) {
//                 setState(() {
//                   _currentStepIndex++;
//                   _selectedAnswerIndex = null;
//                   _showCorrectAnswer = false;
//                   _isAnswerCorrect = false;
//                 });
//               } else {
//                 _playCelebration();
//                 showDialog(
//                   context: context,
//                   barrierDismissible: false,
//                   builder: (context) => _buildCompletionDialog(),
//                 );
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: _currentStepIndex < widget.steps.length - 1 
//                   ? Color(0xFF4A69BB) 
//                   : Colors.green,
//               foregroundColor: Colors.white,
//               padding: EdgeInsets.symmetric(horizontal: 25, vertical: 12),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               elevation: 4,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCompletionDialog() {
//     return Dialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//       child: Container(
//         padding: EdgeInsets.all(30),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(Icons.emoji_events, size: 80, color: Colors.amber),
//             SizedBox(height: 20),
//             Text(
//               '🎉 Earthquake Safety Master!',
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF4A69BB),
//               ),
//             ),
//             SizedBox(height: 15),
//             Text(
//               'You\'ve learned how to Drop, Cover, and Hold!',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 16,
//                 color: Colors.grey.shade700,
//               ),
//             ),
//             SizedBox(height: 10),
//             Text(
//               'Remember to practice with your family! 🏠',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey.shade600,
//               ),
//             ),
//             SizedBox(height: 25),
//             ElevatedButton.icon(
//               icon: Icon(Icons.home_rounded),
//               label: Text('Back to Safety Lessons'),
//               onPressed: () {
//                 Navigator.pop(context);
//                 Navigator.pop(context);
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green,
//                 foregroundColor: Colors.white,
//                 padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final step = widget.steps[_currentStepIndex];

//     return Scaffold(
//       backgroundColor: Color(0xFFF8F9FA),
//       body: Stack(
//         children: [
//           Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topCenter,
//                 end: Alignment.bottomCenter,
//                 colors: [
//                   Color(0xFFE3F2FD).withValues(alpha: 0.3),
//                   Color(0xFFF3E5F5).withValues(alpha: 0.3),
//                 ],
//               ),
//             ),
//           ),
          
//           SafeArea(
//             child: Column(
//               children: [
//                 Container(
//                   padding: EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                       colors: [
//                         widget.moduleColor.withValues(alpha: 0.9),
//                         widget.moduleColor,
//                       ],
//                     ),
//                     borderRadius: BorderRadius.vertical(
//                       bottom: Radius.circular(30),
//                     ),
//                     boxShadow: [
//                       BoxShadow(
//                         color: widget.moduleColor.withValues(alpha: 0.4),
//                         blurRadius: 15,
//                         offset: Offset(0, 5),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     children: [
//                       Row(
//                         children: [
//                           IconButton(
//                             icon: Icon(Icons.arrow_back_rounded, 
//                                 color: Colors.white, size: 28),
//                             onPressed: () => Navigator.pop(context),
//                           ),
//                           Expanded(
//                             child: Text(
//                               widget.moduleName,
//                               style: TextStyle(
//                                 fontSize: 22,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                               textAlign: TextAlign.center,
//                             ),
//                           ),
//                           SizedBox(width: 48),
//                         ],
//                       ),
//                       _buildProgressIndicator(),
//                     ],
//                   ),
//                 ),

//                 Expanded(
//                   child: SingleChildScrollView(
//                     padding: EdgeInsets.all(20),
//                     child: Column(
//                       children: [
//                         Stack(
//                           alignment: Alignment.center,
//                           children: [
//                             ScaleTransition(
//                               scale: Tween(begin: 0.9, end: 1.0).animate(
//                                 CurvedAnimation(
//                                   parent: _animationController,
//                                   curve: Curves.elasticOut,
//                                 ),
//                               ),
//                               child: Container(
//                                 height: 180,
//                                 child: Icon(
//                                   _getStepMainIcon(step),
//                                   size: 100,
//                                   color: _getStepColor(step),
//                                 ),
//                               ),
//                             ),
//                             if (_isCelebrating)
//                               Icon(
//                                 Icons.celebration,
//                                 size: 120,
//                                 color: Colors.amber,
//                               ),
//                           ],
//                         ),

//                         SizedBox(height: 25),

//                         if (step['type'] == 'instruction')
//                           _buildInstructionStep(step),

//                         if (step['type'] == 'quiz')
//                           _buildQuizStep(step),
//                       ],
//                     ),
//                   ),
//                 ),

//                 _buildNavigationButtons(),
//               ],
//             ),
//           ),

//           ConfettiWidget(
//             confettiController: _confettiController,
//             blastDirectionality: BlastDirectionality.explosive,
//             shouldLoop: false,
//             colors: const [
//               Colors.green,
//               Colors.blue,
//               Colors.pink,
//               Colors.orange,
//               Colors.purple,
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   IconData _getStepMainIcon(Map<String, dynamic> step) {
//     if (step['type'] == 'quiz') return Icons.quiz;
    
//     String text = (step['text'] ?? '').toLowerCase();
//     if (text.contains('drop')) return Icons.arrow_downward;
//     if (text.contains('cover')) return Icons.shield;
//     if (text.contains('hold')) return Icons.accessibility;
//     if (text.contains('check') || text.contains('injuries')) return Icons.medical_services;
//     if (text.contains('elevator') || text.contains('hazard')) return Icons.warning;
    
//     return Icons.safety_check;
//   }

//   Color _getStepColor(Map<String, dynamic> step) {
//     if (step['type'] == 'quiz') return Color(0xFF4A69BB);
    
//     String text = (step['text'] ?? '').toLowerCase();
//     if (text.contains('drop')) return Colors.blue;
//     if (text.contains('cover')) return Colors.green;
//     if (text.contains('hold')) return Colors.orange;
//     if (text.contains('check') || text.contains('injuries')) return Colors.red;
//     if (text.contains('elevator') || text.contains('hazard')) return Colors.amber;
    
//     return Colors.purple;
//   }
// }