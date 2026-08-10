import sys
import os

PROJECT_ROOT = os.path.dirname(
    os.path.dirname(os.path.abspath(__file__))
)

SKILLS_FOLDER = os.path.join(
    PROJECT_ROOT,
    "artificial_intelligence_skills"
)

sys.path.append(SKILLS_FOLDER)


from buyer_skill import get_buyer_summary
from spend_skill import get_spend_summary
from game_skill import get_top_games
from loyalty_skill import get_loyalty_summary

from rca_skill import (
    get_rca_summary,
    get_spend_dimension_rca,
    get_game_developer_rca
)

from llm_response import generate_business_response


def detect_intent(question):

    question = question.lower()

    if (
        "why" in question
        or "decline" in question
        or "drop" in question
        or "root cause" in question
        or "rca" in question
        or "anomaly" in question
    ):
        return "RCA"

    if (
        "loyal" in question
        or "loyalty" in question
        or "repeat" in question
        or "one time" in question
    ):
        return "LOYALTY"

    if (
        "game" in question
        or "games" in question
    ):
        return "GAME"

    if (
        "buyer" in question
        or "buyers" in question
    ):
        return "BUYER"

    if (
        "spend" in question
        or "revenue" in question
        or "transaction" in question
        or "refund" in question
    ):
        return "SPEND"

    return "UNKNOWN"


def run_agent(question, date_key=None):

    intent = detect_intent(question)

    if intent == "BUYER":

        if date_key is None:
            return {
                "error": "A date is required for buyer analysis."
            }

        return {
            "skill_used": "Buyer Skill",
            "result": get_buyer_summary(date_key)
        }


    if intent == "SPEND":

        if date_key is None:
            return {
                "error": "A date is required for spend analysis."
            }

        return {
            "skill_used": "Spend Skill",
            "result": get_spend_summary(date_key)
        }


    if intent == "GAME":

        if date_key is None:
            return {
                "error": "A date is required for game analysis."
            }

        return {
            "skill_used": "Game Skill",
            "result": get_top_games(date_key)
        }


    if intent == "LOYALTY":

        return {
            "skill_used": "Loyalty Skill",
            "result": get_loyalty_summary()
        }


    if intent == "RCA":

        if date_key is None:
            return {
                "error": "A date is required for root cause analysis."
            }

        summary = get_rca_summary(date_key)

        if not summary.get("anomaly_found"):

            return {
                "skill_used": "RCA Skill",
                "result": summary
            }


        if summary.get("business_rca_ready") == "NO":

            return {
                "skill_used": "RCA Skill",

                "result": {
                    "summary": summary,

                    "decision":
                        "Business RCA stopped because data "
                        "or pipeline reliability checks failed."
                }
            }


        spend_contributors = get_spend_dimension_rca(
            date_key
        )

        game_developer_contributors = (
            get_game_developer_rca(date_key)
        )

        return {
            "skill_used": "RCA Skill",

            "result": {
                "summary": summary,

                "top_country_device_contributors":
                    spend_contributors,

                "top_game_developer_contributors":
                    game_developer_contributors
            }
        }


    return {
        "skill_used": None,

        "message":
            "The agent could not identify the appropriate "
            "governed analytics skill."
    }


def answer_question(question, date_key=None):

    agent_result = run_agent(
        question=question,
        date_key=date_key
    )

    if "error" in agent_result:
        return agent_result["error"]

    final_answer = generate_business_response(
        question,
        agent_result
    )

    return final_answer


if __name__ == "__main__":

    question = "Why did spend decline on May 23?"

    final_answer = answer_question(
        question=question,
        date_key=20260523
    )

    print("\n========================================")
    print("PLAYIQ AI ANSWER")
    print("========================================")

    print(final_answer)