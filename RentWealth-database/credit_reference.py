"""Executable explanation of the proposed deck rules. NOT a production underwriting model."""
from dataclasses import dataclass
from pathlib import Path
import json

@dataclass(frozen=True)
class MonthFacts:
    verified: bool=True
    meets_local_minimum_rent: bool=True
    arrears_carried: bool=False
    missed_agreed_deadline: bool=False
    paid_in_optional_grace: bool=False
    approved_plan_met: bool=False
    lender_funded: bool=False
    portion_count: int=1

def classify(f:MonthFacts):
    if not f.verified or not f.meets_local_minimum_rent:return ('under_review',None)
    if f.arrears_carried:return ('arrears_carried',-30)
    if f.missed_agreed_deadline:return ('late',-15)
    if f.lender_funded:return ('funded_no_reward',0)
    if f.paid_in_optional_grace:return ('within_grace',10)
    if f.approved_plan_met:return ('plan_met',15)
    return ('full_on_time',25)

def replay(deltas,start=500,floor=300,ceiling=850):
    out=[start]
    for change in deltas:out.append(max(floor,min(ceiling,out[-1]+change)))
    return out

def indicative_precheck(*,score,verified_months,has_arrears=False,is_stale=False,verified=True,
                       partner_approved=True,affordability_complete=True,risk_hold=False,
                       minimum_score=650,minimum_months=6):
    # A pass is a partner-policy precheck, never final loan approval.
    return (score>=minimum_score and verified_months>=minimum_months and not has_arrears
            and not is_stale and verified and partner_approved and affordability_complete and not risk_hold)

def self_test():
    checks={}
    def check(name,condition):checks[name]=bool(condition)
    able=replay([25]*12)
    cain=replay([-15,-30]*6)
    bad=replay([25]*4+[-15]+[25]*7)
    check('Able matches every score in pitch deck',able==[500,525,550,575,600,625,650,675,700,725,750,775,800])
    check('Cain matches every clamped score in pitch deck',cain==[500,485,455,440,410,395,365,350,320,305,300,300,300])
    check('One bad month matches deck endpoint and delays crossing to month 8',bad[-1]==760 and next(i for i,s in enumerate(bad) if s>=650)==8)
    check('Score never exceeds 850',replay([25]*100)[-1]==850)
    check('Four timely portions yield one monthly award',classify(MonthFacts(portion_count=4))==('full_on_time',25))
    check('Approved milestones met earns 15',classify(MonthFacts(approved_plan_met=True,portion_count=2))==('plan_met',15))
    check('Optional grace tier earns 10',classify(MonthFacts(paid_in_optional_grace=True))==('within_grace',10))
    check('Late plus carried arrears uses only highest severity',classify(MonthFacts(arrears_carried=True,missed_agreed_deadline=True))==('arrears_carried',-30))
    check('Lender top-up earns no automatic positive points',classify(MonthFacts(lender_funded=True))==('funded_no_reward',0))
    check('Unverified source goes under review',classify(MonthFacts(verified=False))[1] is None)
    check('Unrealistic rent does not earn history',classify(MonthFacts(meets_local_minimum_rent=False))[1] is None)
    check('High score with arrears fails precheck',not indicative_precheck(score=800,verified_months=12,has_arrears=True))
    check('High score with thin history fails precheck',not indicative_precheck(score=750,verified_months=5))
    check('Stale high score fails precheck',not indicative_precheck(score=750,verified_months=12,is_stale=True))
    check('No approved lender means no live precheck',not indicative_precheck(score=750,verified_months=12,partner_approved=False))
    check('Qualifying evidence can pass indicative precheck',indicative_precheck(score=650,verified_months=6))
    report={'checks':checks,'passed':sum(checks.values()),'total':len(checks),'able':able,'cain':cain,'one_bad_month':bad}
    Path(__file__).with_name('credit-reference-checks.json').write_text(json.dumps(report,indent=2)+'\n')
    print(f"{report['passed']}/{report['total']} deck/rule checks passed")
    assert all(checks.values())

if __name__=='__main__':self_test()
