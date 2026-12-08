def assess_risk(fake_probability: float, is_speaker_verified: bool):
    if fake_probability > 0.75:
        return {"risk_level": "HIGH RISK", "action": "BLOCK & REQUIRE ADDITIONAL VERIFICATION"}
    elif fake_probability > 0.40 or not is_speaker_verified:
        return {"risk_level": "MEDIUM RISK", "action": "WARN USER"}
    else:
        return {"risk_level": "LOW RISK", "action": "ALLOW"}
