import sys
import os


# ============================================================
# PROJECT PATHS
# ============================================================

PROJECT_ROOT = os.path.dirname(
    os.path.dirname(os.path.abspath(__file__))
)

AGENT_FOLDER = os.path.join(
    PROJECT_ROOT,
    "artificial_intelligence_agent"
)

SKILLS_FOLDER = os.path.join(
    PROJECT_ROOT,
    "artificial_intelligence_skills"
)

sys.path.insert(0, PROJECT_ROOT)
sys.path.insert(0, AGENT_FOLDER)
sys.path.insert(0, SKILLS_FOLDER)


from artificial_intelligence_agent.agent import run_agent


# ============================================================
# TEST QUESTIONS
# ============================================================

tests = [

    {
        "question": "Why did spend decline on May 23?",
        "date_key": 20260523,
        "expected_skill": "RCA Skill"
    },

    {
        "question": "How many buyers did we have on August 7?",
        "date_key": 20260807,
        "expected_skill": "Buyer Skill"
    },

    {
        "question": "What was spend on August 7?",
        "date_key": 20260807,
        "expected_skill": "Spend Skill"
    },

    {
        "question": "Which games performed best on August 7?",
        "date_key": 20260807,
        "expected_skill": "Game Skill"
    },

    {
        "question": "What does our loyalty distribution look like?",
        "date_key": None,
        "expected_skill": "Loyalty Skill"
    }
]


# ============================================================
# RUN TESTS
# ============================================================

for test in tests:

    print("\n========================================")
    print("QUESTION")
    print("========================================")
    print(test["question"])

    result = run_agent(
        question=test["question"],
        date_key=test["date_key"]
    )

    actual_skill = result.get("skill_used")

    if actual_skill == test["expected_skill"]:
        print("PASS")
    else:
        print("FAIL")

    print("Expected Skill:", test["expected_skill"])
    print("Actual Skill:", actual_skill)