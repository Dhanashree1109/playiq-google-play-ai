import sys
import os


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


from artificial_intelligence_agent.agent import answer_question


question = "Why did spend decline on May 23?"

answer = answer_question(
    question=question,
    date_key=20260523
)

print("\n========================================")
print("QUESTION")
print("========================================")
print(question)

print("\n========================================")
print("PLAYIQ AI ANSWER")
print("========================================")
print(answer)