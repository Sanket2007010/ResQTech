// lib/data/earthquake_module.dart

final earthquakeModuleSteps = [
  {
    "type": "introduction",
    "title": "🌍 Earthquake Safety Adventure",
    "text": "Hello! I'm your Safety Buddy. Let's learn how to stay safe during earthquakes! Earthquakes can be scary, but knowing what to do will help you stay safe!",
    "lottie": "assets/earthquake/intro.json",
    "tts": true,
    "interactive_type": "character_intro",
    "character_message": "I'll guide you through each safety step!",
  },
  {
    "type": "instruction",
    "title": "Step 1: DROP Like a Turtle! 🐢",
    "text": "When the ground starts shaking, immediately DROP down to your hands and knees. This position protects you from falling and lets you move if needed.",
    "lottie": "assets/earthquake/drop.json",
    "tts": true,
    "interactive_type": "tap_reveal",
    "reveal_text": "Practice dropping now! Get on your hands and knees like a turtle!",
    "fun_fact": "Did you know? The 'Drop' position helps prevent you from being knocked down by the shaking!",
    "voice_prompt": "Let's practice! When I say 'Earthquake!', drop to the ground!",
  },
  {
    "type": "instruction",
    "title": "Step 2: COVER Like a Bug! 🐞",
    "text": "Find a sturdy table or desk and COVER your head and neck with your arms. If there's no table, cover against an interior wall away from windows.",
    "lottie": "assets/earthquake/cover.json",
    "tts": true,
    "interactive_type": "drag_drop",
    "drag_items": ["Sturdy Table", "Window", "Tall Furniture"],
    "correct_drop": "Sturdy Table",
    "safety_tip": "Stay away from windows that can break and glass that can hurt you!",
  },
  {
    "type": "instruction",
    "title": "Step 3: HOLD On Tight! 🦸",
    "text": "HOLD on to your shelter until the shaking stops. Be ready to move with it if it shifts. Count slowly to 60 - most earthquakes last less than a minute!",
    "lottie": "assets/earthquake/hold.json",
    "tts": true,
    "interactive_type": "counting_game",
    "count_target": 60,
    "game_instruction": "Let's practice holding! Tap the screen 60 times (1 per second)!",
  },
  {
    "type": "quiz",
    "title": "Quick Check! 🧠",
    "question": "What is the correct order of actions when an earthquake starts?",
    "options": [
      "Run, Hide, Tell",
      "Drop, Cover, Hold",
      "Scream, Panic, Freeze"
    ],
    "answer": 1,
    "lottie": "assets/earthquake/quiz1.json",
    "feedback_correct": "Excellent! Drop, Cover, Hold is the safety mantra!",
    "feedback_incorrect": "Remember: Drop like a turtle, Cover like a bug, Hold like a superhero!",
    "reward_stars": 3,
  },
  {
    "type": "interactive_scenario",
    "title": "Practice Time! 🏠",
    "scenario": "You're in your classroom when an earthquake starts. Where should you go?",
    "background": "assets/earthquake/classroom_scene.json",
    "choices": [
      {
        "text": "Hide under your desk",
        "correct": true,
        "feedback": "Perfect! Your desk is a great shelter!"
      },
      {
        "text": "Run to the doorway",
        "correct": false,
        "feedback": "Doorways aren't always safest. Better to drop and cover!"
      },
      {
        "text": "Stand near the window",
        "correct": false,
        "feedback": "Windows can break during earthquakes. Stay away!"
      }
    ],
    "lottie": "assets/earthquake/scenario1.json",
  },
  {
    "type": "instruction",
    "title": "After the Shaking Stops 🚨",
    "text": "Check yourself for injuries first. Then check people around you. Remember: You are the most important helper if you're safe!",
    "lottie": "assets/earthquake/after_check.json",
    "tts": true,
    "interactive_type": "first_aid_practice",
    "practice_items": ["Check breathing", "Look for injuries", "Stay calm"],
  },
  {
    "type": "instruction",
    "title": "Danger Zones to Avoid! ⚠️",
    "text": "Never use elevators - they can get stuck! Watch for falling objects, broken glass, and damaged buildings. Use stairs carefully.",
    "lottie": "assets/earthquake/dangers.json",
    "tts": true,
    "interactive_type": "spot_the_danger",
    "dangers": ["Elevator", "Broken Glass", "Fallen Power Lines"],
    "safe_spots": ["Stairs", "Open Area", "Sturdy Shelter"],
  },
  {
    "type": "quiz",
    "title": "Safety Superstar Quiz! 🌟",
    "question": "Why should you avoid elevators after an earthquake?",
    "options": [
      "They might be too slow",
      "They could lose power and trap you",
      "They're usually crowded"
    ],
    "answer": 1,
    "lottie": "assets/earthquake/quiz2.json",
    "feedback_correct": "Smart thinking! Elevators can trap people during power outages!",
    "feedback_incorrect": "Remember: Earthquakes can cause power failures - stairs are safer!",
    "reward_stars": 2,
  },
  {
    "type": "interactive_scenario",
    "title": "Real-life Practice! 🏢",
    "scenario": "You're in a tall building during an earthquake. The shaking stops. What do you do next?",
    "background": "assets/earthquake/building_scene.json",
    "choices": [
      {
        "text": "Take the elevator down quickly",
        "correct": false,
        "feedback": "Elevators are dangerous after earthquakes! Use stairs carefully."
      },
      {
        "text": "Check for injuries, then use stairs",
        "correct": true,
        "feedback": "Excellent! Safety first, then careful evacuation!"
      },
      {
        "text": "Jump out the window",
        "correct": false,
        "feedback": "Never jump! Wait for help or evacuate safely."
      }
    ],
    "lottie": "assets/earthquake/scenario2.json",
  },
  {
    "type": "instruction",
    "title": "Make a Family Plan! 👨‍👩‍👧‍👦",
    "text": "Talk with your family about where to meet after an earthquake. Choose a safe spot outside your home. Practice earthquake drills together!",
    "lottie": "assets/earthquake/family_plan.json",
    "tts": true,
    "interactive_type": "family_plan_creator",
    "plan_elements": ["Meeting Spot", "Emergency Contacts", "Safety Kit"],
  },
  {
    "type": "instruction",
    "title": "Emergency Kit Essentials! 🎒",
    "text": "Prepare a small backpack with: flashlight, water, snacks, first aid kit, and a whistle. Keep it where you can grab it quickly!",
    "lottie": "assets/earthquake/emergency_kit.json",
    "tts": true,
    "interactive_type": "kit_packing_game",
    "items_to_pack": ["Water Bottle", "Flashlight", "First Aid Kit", "Whistle"],
    "wrong_items": ["Video Games", "Teddy Bear"],
  },
  {
    "type": "quiz",
    "title": "Final Challenge! 🏆",
    "question": "What should be in your emergency kit?",
    "options": [
      "Flashlight, water, first aid kit",
      "Video games and snacks",
      "Heavy books and toys"
    ],
    "answer": 0,
    "lottie": "assets/earthquake/final_quiz.json",
    "feedback_correct": "You're an earthquake safety expert now! 🌟",
    "feedback_incorrect": "Remember: useful items like light, water, and medical supplies!",
    "reward_stars": 5,
  },
  {
    "type": "completion",
    "title": "Congratulations! 🎉",
    "text": "You've completed Earthquake Safety Training! You now know how to Drop, Cover, Hold and stay safe! Remember to practice with your family!",
    "lottie": "assets/earthquake/celebration.json",
    "tts": true,
    "certificate_unlocked": true,
    "badge_earned": "Earthquake Safety Expert",
    "next_steps": "Practice your family earthquake drill this week!",
  },
];

// Additional helper data for the module
final earthquakeModuleData = {
  "module_name": "Earthquake Safety Adventure",
  "module_color": "Color(0xFFFF6B35)", // Safety orange
  "module_icon": "🌍",
  "difficulty": "Beginner",
  "duration": "15-20 minutes",
  "learning_objectives": [
    "Learn Drop, Cover, Hold technique",
    "Identify safe spots in different locations",
    "Create a family emergency plan",
    "Build an emergency kit"
  ],
  "key_vocabulary": [
    {"word": "Earthquake", "definition": "When the ground shakes suddenly"},
    {"word": "Drop", "definition": "Get down on hands and knees"},
    {"word": "Cover", "definition": "Protect head under shelter"},
    {"word": "Hold", "definition": "Grip shelter until shaking stops"}
  ],
  "safety_tips": [
    "Practice earthquake drills monthly",
    "Identify safe spots in each room",
    "Keep shoes by your bed",
    "Learn how to turn off gas and water"
  ]
};

// Interactive practice scenarios
final earthquakePracticeScenarios = [
  {
    "title": "Home Safety Scout",
    "description": "Can you find 3 safe spots in your home?",
    "task": "Take a photo or draw safe spots in different rooms",
    "reward": "Home Safety Scout Badge"
  },
  {
    "title": "Family Drill Captain",
    "description": "Lead your family in an earthquake drill",
    "task": "Practice Drop, Cover, Hold with your family",
    "reward": "Drill Captain Certificate"
  },
  {
    "title": "Emergency Kit Builder",
    "description": "Help assemble your family's emergency kit",
    "task": "Gather essential items for your kit",
    "reward": "Emergency Preparedness Star"
  }
];