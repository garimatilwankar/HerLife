"""All Learn articles live here, so content is edited in one place.

The education router syncs this list into the database on the first
request after the server starts: new titles are added, changed ones are
updated, and titles removed from this list are deleted.

Body format, read by the app:
- A block starting with a heading line (What it is, Why it happens,
  What you can try, Watch for, See a doctor if, Get help now if) shows
  as a section title.
- Lines starting with "- " show as bullet points.
- Blocks are separated by a blank line.

Every article is general information, not a diagnosis. All content must
be reviewed by the clinical advisor before launch.
"""
from textwrap import dedent


def _body(text: str) -> str:
    return dedent(text).strip()


WHO = ("World Health Organization", "https://www.who.int")
NHS = ("NHS", "https://www.nhs.uk")
ACOG = ("ACOG", "https://www.acog.org")
FOGSI = ("FOGSI", "https://www.fogsi.org")
MAYO = ("Mayo Clinic", "https://www.mayoclinic.org")
MENO = ("The Menopause Society", "https://www.menopause.org")
TELEMANAS = ("Tele MANAS, Government of India", "https://telemanas.mohfw.gov.in")


def _article(title, summary, category, stage, source, content):
    return {
        "title": title,
        "summary": summary,
        "category": category,
        "lifecycle_stage": stage,
        "source_name": source[0],
        "source_url": source[1],
        "content": _body(content),
    }


ARTICLES = [
    # ------------------------------------------------------------------
    # Growing up
    # ------------------------------------------------------------------
    _article(
        "Your first periods",
        "What to expect in the first year or two, and when to ask for help.",
        "Growing up",
        "Adolescence",
        NHS,
        """
        What it is
        Most girls get their first period between 10 and 15. It usually comes about two years after breasts start to grow.

        For the first year or two, periods are often irregular. A gap of three weeks, then six weeks, is common while your body settles into a rhythm.

        What you can try
        - Keep a pad in your school bag so you are never caught off guard
        - Log each period in HerLife, even if it is short
        - Talk to someone you trust, like your mother, an older sister or a school nurse

        See a doctor if
        - You have not had a period by 15
        - A period lasts more than 7 days
        - You soak a pad every hour or two
        - Pain makes you miss school
        """,
    ),
    _article(
        "Pads, cups and tampons",
        "How each one works and how often to change it.",
        "Periods",
        None,
        NHS,
        """
        What it is
        There is no single right choice. Many people use different products on different days.

        - Pads: easy to use. Change every 4 to 6 hours, sooner on heavy days
        - Cloth pads: wash in cold water, then dry fully in sunlight
        - Menstrual cups: empty and rinse every 8 to 12 hours, and boil between periods
        - Tampons: change every 4 to 8 hours and never leave one in overnight for longer than that

        What you can try
        - Wash your hands before and after changing
        - Use the lowest absorbency that works for your flow

        Get help now if
        - You use a tampon or cup and suddenly get a high fever, rash, vomiting or feel faint. Remove it and get urgent care, as this can be toxic shock syndrome
        """,
    ),

    # ------------------------------------------------------------------
    # Periods
    # ------------------------------------------------------------------
    _article(
        "Your cycle in four phases",
        "What happens in your body from one period to the next.",
        "Periods",
        "Menstruation",
        ACOG,
        """
        What it is
        A cycle is counted from the first day of one period to the first day of the next. For adults, anything from 21 to 35 days is common.

        - Period: the lining of the womb sheds, usually for 2 to 7 days
        - Follicular phase: an egg matures and energy often rises
        - Ovulation: the egg is released, about 14 days before your next period, not always on day 14
        - Luteal phase: the body prepares for a possible pregnancy. PMS symptoms can show up here

        What you can try
        - Log at least three periods so HerLife can learn your pattern
        - Notice how your mood and energy change across the phases

        See a doctor if
        - Your cycles are often shorter than 21 days or longer than 35
        """,
    ),
    _article(
        "What a normal period looks like",
        "Length, flow and colour, and the signs that are worth checking.",
        "Periods",
        None,
        NHS,
        """
        What it is
        A typical period lasts 2 to 7 days. Flow is usually heavier in the first two days, then lighter.

        Red, dark brown and pink are all normal colours. Small clots on heavy days are common too.

        Watch for
        - Bleeding between periods or after sex
        - Periods that suddenly change a lot from your usual pattern
        - Clots bigger than a one rupee coin

        See a doctor if
        - A period lasts more than 7 days
        - You bleed between periods or after sex
        - Your cycle changes and stays changed for three months
        """,
    ),
    _article(
        "Period pain and what helps",
        "Why cramps happen and simple ways to ease them.",
        "Periods",
        None,
        MAYO,
        """
        Why it happens
        During a period, the womb squeezes to shed its lining. Chemicals called prostaglandins cause these squeezes, and more of them means stronger cramps.

        What you can try
        - A hot water bag on your lower belly or back
        - Gentle movement like walking or stretching
        - A warm bath
        - Over-the-counter pain relief such as ibuprofen, taken early. Ask a pharmacist which one is safe for you

        See a doctor if
        - Pain stops you from going to college, work or school
        - Pain relief does not help
        - Pain is new, or gets worse each month
        - You also have pain during sex or when you go to the toilet
        """,
    ),
    _article(
        "Heavy periods",
        "How to tell if your flow is heavier than it should be.",
        "Periods",
        None,
        NHS,
        """
        What it is
        Heavy periods are common and treatable. They can come from fibroids, thyroid problems, PCOS or hormone changes, and sometimes no cause is found.

        Watch for
        - Changing a pad every 1 to 2 hours
        - Needing double protection, like a pad and a cup
        - Bleeding through to your clothes or bedding
        - Feeling tired, breathless or dizzy, which can be a sign of low iron

        What you can try
        - Log your flow each day so you can show your doctor
        - Eat iron-rich foods like green leafy vegetables, dals and chana

        Get help now if
        - You soak a pad every hour for several hours, or feel faint
        """,
    ),
    _article(
        "Missed or late period",
        "Common reasons a period comes late, and what to do next.",
        "Periods",
        None,
        NHS,
        """
        Why it happens
        A late period is not always a sign of a problem. Common reasons include:
        - Pregnancy
        - Stress, travel or illness
        - Big changes in eating or exercise
        - PCOS or thyroid problems
        - Breastfeeding
        - Starting perimenopause

        What you can try
        - If there is any chance you are pregnant, take a home pregnancy test
        - Keep logging, as one late period on its own is common

        See a doctor if
        - You have missed three periods in a row
        - A pregnancy test is positive
        - You have strong pain in your lower belly with a missed period
        """,
    ),
    _article(
        "PMS and PMDD",
        "Mood and body changes before your period, and when they are more than PMS.",
        "Periods",
        None,
        ACOG,
        """
        What it is
        PMS is a group of symptoms in the week or two before a period: bloating, sore breasts, cravings, irritability and low mood. They ease once the period starts.

        PMDD is a more severe form. The mood changes are strong enough to affect your work, studies or relationships.

        What you can try
        - Regular sleep and gentle exercise
        - Less salt and caffeine in the days before your period
        - Track your mood in daily check-ins to see the pattern

        See a doctor if
        - Mood changes before your period affect your daily life
        - The same symptoms come back every month

        Get help now if
        - You have thoughts of harming yourself. Call Tele MANAS on 14416, free, any time
        """,
    ),

    # ------------------------------------------------------------------
    # PCOS and PCOD
    # ------------------------------------------------------------------
    _article(
        "PCOS and PCOD explained",
        "A common hormone condition that affects periods, skin and more.",
        "PCOS",
        None,
        WHO,
        """
        What it is
        PCOS, often called PCOD in India, is a common hormone condition. It affects roughly 1 in 10 women of reproductive age, and many do not know they have it.

        A doctor usually diagnoses it when you have two of these three:
        - Irregular or missing periods
        - Signs of higher male hormones, like acne or extra facial hair, or a blood test showing them
        - Many small follicles on the ovaries in an ultrasound

        Watch for
        - Cycles longer than 35 days
        - Acne, thinning scalp hair or extra hair on the face and body
        - Dark, velvety skin on the neck or underarms

        See a doctor if
        - You notice two or more of these signs
        - You have had PCOS for years and have not had your sugar levels checked recently
        """,
    ),
    _article(
        "Living well with PCOS",
        "Food, movement and sleep habits that help your hormones.",
        "PCOS",
        None,
        FOGSI,
        """
        Why it happens
        Many people with PCOS have insulin resistance, which means the body has to work harder to manage sugar. This can affect hormones and periods.

        What you can try
        - Choose whole grains like millets, oats and brown rice more often than maida
        - Add protein to every meal: dal, paneer, eggs, curd or sprouts
        - Move for 30 minutes most days. Walking and strength training both help
        - Sleep 7 to 8 hours, as poor sleep makes insulin resistance worse
        - Track your cycles in HerLife to see how your habits affect them

        These habits help whatever your body size. You do not need a weight target to benefit.

        See a doctor if
        - You want help with irregular periods, skin or hair
        - You are planning a pregnancy
        """,
    ),
    _article(
        "PCOS, skin and hair",
        "Why acne and hair changes happen with PCOS, and what can help.",
        "PCOS",
        None,
        MAYO,
        """
        Why it happens
        Higher levels of male hormones in PCOS can cause acne along the jaw, extra hair on the face or body, and thinning hair on the scalp.

        What you can try
        - Use a gentle face wash twice a day and avoid scrubbing hard
        - Do not pick or squeeze spots
        - Threading, waxing or laser can manage unwanted hair

        See a doctor if
        - These changes affect your confidence or daily life
        - Hair changes are sudden or very fast

        A doctor or dermatologist can suggest treatments that work on the hormones behind these changes.
        """,
    ),

    # ------------------------------------------------------------------
    # Conditions
    # ------------------------------------------------------------------
    _article(
        "Endometriosis",
        "When period pain is severe and keeps coming back.",
        "Conditions",
        None,
        WHO,
        """
        What it is
        Endometriosis is when tissue like the lining of the womb grows outside it. It affects about 1 in 10 women and can take years to be diagnosed, because severe pain is often treated as normal.

        Watch for
        - Period pain that pain relief does not help
        - Pain during or after sex
        - Pain when passing stool or urine during your period
        - Trouble getting pregnant

        What you can try
        - Log your pain level every day of your period
        - Use the health summary in Settings to show your doctor the pattern

        See a doctor if
        - Pain stops you from doing everyday things
        - You have any of the signs above
        """,
    ),
    _article(
        "Fibroids",
        "Common, non-cancer growths in the womb.",
        "Conditions",
        None,
        NHS,
        """
        What it is
        Fibroids are growths made of muscle in or around the womb. They are not cancer and are very common, especially from the 30s onwards. Many women with fibroids have no symptoms at all.

        Watch for
        - Heavy or long periods
        - A feeling of pressure or fullness in the lower belly
        - Needing to pass urine often
        - Constipation or lower back pain

        See a doctor if
        - Your periods become heavier than before
        - You feel pressure or swelling in your belly

        An ultrasound can show fibroids. Many need no treatment, only regular check-ups.
        """,
    ),
    _article(
        "Anaemia and iron",
        "Why so many women in India have low iron, and how to raise it.",
        "Conditions",
        None,
        WHO,
        """
        What it is
        Anaemia means your blood has less haemoglobin than it needs to carry oxygen. More than half of women in India have it, often because of low iron and heavy periods.

        Watch for
        - Feeling tired all the time
        - Breathlessness on stairs
        - Pale skin, nails or inner eyelids
        - Headaches or feeling dizzy

        What you can try
        - Eat iron-rich foods: palak, methi, rajma, chana, dals, eggs, fish and meat
        - Add vitamin C with meals, like lemon, amla or guava, to absorb more iron
        - Keep tea and coffee at least an hour away from meals

        See a doctor if
        - You have the signs above. A simple blood test checks your haemoglobin
        - Your doctor prescribes iron tablets, take them for as long as advised
        """,
    ),
    _article(
        "Thyroid and your cycle",
        "How an underactive or overactive thyroid can change your periods.",
        "Conditions",
        None,
        MAYO,
        """
        What it is
        The thyroid is a small gland in your neck that controls energy. Thyroid problems are common in women and can change your periods.

        - Underactive thyroid: heavier or longer periods, tiredness, feeling cold, weight gain, dry skin
        - Overactive thyroid: lighter or fewer periods, fast heartbeat, feeling anxious, feeling hot, weight loss

        Watch for
        - Period changes along with the signs above
        - A swelling at the front of your neck

        See a doctor if
        - You notice these signs. A blood test called TSH checks your thyroid
        - You already take thyroid medicine and your periods change
        """,
    ),
    _article(
        "Urinary tract infections",
        "Burning when you pass urine, and how to prevent it coming back.",
        "Conditions",
        None,
        NHS,
        """
        What it is
        A urinary tract infection, or UTI, is an infection of the bladder. It is very common in women.

        Watch for
        - Burning or pain when you pass urine
        - Needing to go often, even when little comes out
        - Cloudy or strong-smelling urine
        - Pain low in your belly

        What you can try
        - Drink plenty of water
        - Do not hold urine for long
        - Wipe from front to back
        - Pass urine soon after sex

        See a doctor if
        - Symptoms do not get better in a day or two
        - You are pregnant
        - You see blood in your urine

        Get help now if
        - You have a fever, shivering, or pain in your back or side
        """,
    ),

    # ------------------------------------------------------------------
    # Pregnancy
    # ------------------------------------------------------------------
    _article(
        "First trimester basics",
        "What weeks 1 to 12 are like and what to do first.",
        "Pregnancy",
        "Pregnancy",
        WHO,
        """
        What it is
        The first trimester is the first 12 weeks. Your body changes fast even though the bump is not visible yet.

        Common feelings include nausea, tiredness, sore breasts and needing to pass urine more often.

        What you can try
        - Book your first antenatal check-up as soon as you know
        - Take folic acid every day as your doctor advises, as it protects the baby's brain and spine
        - For nausea, eat small meals often and keep dry snacks like biscuits or khakhra nearby
        - Rest when you can

        See a doctor if
        - You cannot keep food or water down for a day
        - You have any bleeding or cramping
        - You take regular medicines, to check they are safe in pregnancy
        """,
    ),
    _article(
        "Warning signs in pregnancy",
        "Symptoms that need a doctor straight away.",
        "Pregnancy",
        "Pregnancy",
        FOGSI,
        """
        What it is
        Most pregnancies go smoothly, but some signs mean you should not wait for your next check-up.

        Get help now if
        - You have bleeding from the vagina
        - You have a severe headache, blurred vision or see flashing lights
        - Your face, hands or feet swell suddenly
        - You have severe pain in your belly
        - Water leaks from the vagina
        - Your baby is moving less than usual, after you have started feeling regular movements
        - You have a fever, fits or trouble breathing

        Call 108 for an ambulance or 112 for emergencies, or go to the nearest hospital.

        What you can try
        - Save your hospital's number in your phone
        - Keep your antenatal card in your bag
        """,
    ),
    _article(
        "Eating well in pregnancy",
        "What to eat more of, what to avoid, and the papaya question.",
        "Pregnancy",
        "Pregnancy",
        NHS,
        """
        What you can try
        - Iron: dals, green leafy vegetables, eggs and meat if you eat it
        - Calcium: milk, curd, paneer and ragi
        - Protein at every meal
        - Plenty of water through the day

        Watch for
        - Raw or undercooked eggs, meat and fish
        - Unpasteurised milk and cheese made from it
        - Alcohol, which is not safe at any amount
        - More than one or two cups of tea or coffee a day

        Can I eat papaya?
        Ripe papaya in normal amounts is generally considered safe. Raw or half-ripe papaya has a latex that may cause contractions, so it is best avoided.

        See a doctor if
        - You have been told you have gestational diabetes, to plan your meals with them
        """,
    ),

    # ------------------------------------------------------------------
    # After birth
    # ------------------------------------------------------------------
    _article(
        "Healing after delivery",
        "What normal recovery looks like and the signs that need care.",
        "After birth",
        "Postpartum",
        NHS,
        """
        What it is
        Bleeding after birth is normal and can last up to six weeks. It starts heavy and red, then becomes lighter and brownish.

        After a C-section, the wound takes around six weeks to heal. Avoid lifting anything heavier than your baby for a while.

        What you can try
        - Rest whenever your baby sleeps
        - Eat well and drink plenty of water, especially if breastfeeding
        - Go for your six-week check-up

        Get help now if
        - You soak a pad in an hour, or pass large clots
        - You have a fever or smelly discharge
        - Your wound is red, swollen or leaking
        - One leg is painful, red or swollen
        - You have chest pain, trouble breathing or a severe headache
        """,
    ),
    _article(
        "Baby blues or postpartum depression",
        "How to tell normal low days from something that needs support.",
        "After birth",
        "Postpartum",
        TELEMANAS,
        """
        What it is
        Most new mothers feel teary, anxious or low in the first two weeks. These are the baby blues and they pass on their own.

        Postpartum depression is different. It lasts longer than two weeks and affects about 1 in 5 mothers in India. It is an illness, not a weakness, and it gets better with treatment.

        Watch for
        - Feeling low or empty most days for more than two weeks
        - Not enjoying anything, including your baby
        - Feeling you are a bad mother
        - Not sleeping even when your baby sleeps

        What you can try
        - Tell your partner or family how you really feel
        - Accept help with chores and night feeds

        Get help now if
        - You have thoughts of harming yourself or your baby. Call Tele MANAS on 14416, free, any time
        """,
    ),
    _article(
        "Pelvic floor after birth",
        "Simple exercises to rebuild strength and stop leaks.",
        "After birth",
        "Postpartum",
        NHS,
        """
        What it is
        The pelvic floor muscles support your bladder, womb and bowel. Pregnancy and birth stretch them, so small leaks when you cough or laugh are common.

        What you can try
        - Squeeze the muscles you would use to stop passing wind and urine
        - Hold for a few seconds, then fully relax
        - Repeat 10 times, three times a day
        - Build up slowly to longer holds
        - Do not practise while actually passing urine

        You can start gently in the days after birth, once it feels comfortable.

        See a doctor if
        - Leaks have not improved after three months
        - You feel heaviness or a bulge in your vagina
        """,
    ),

    # ------------------------------------------------------------------
    # Menopause
    # ------------------------------------------------------------------
    _article(
        "Signs of perimenopause",
        "The years of change before your periods stop.",
        "Menopause",
        "Perimenopause",
        MENO,
        """
        What it is
        Perimenopause is the time before your last period, when hormone levels rise and fall unevenly. In India it often starts in the early to mid 40s and can last several years.

        Menopause is confirmed once you have gone 12 months in a row without a period.

        Watch for
        - Periods that come closer together, further apart or are heavier
        - Hot flashes and night sweats
        - Trouble sleeping
        - Mood changes, anxiety or brain fog
        - Vaginal dryness

        What you can try
        - Keep logging periods and symptoms to see the pattern
        - You can still get pregnant, so keep using contraception until your doctor says you can stop

        See a doctor if
        - Periods become very heavy or come more often than every three weeks
        - Symptoms affect your sleep or work
        """,
    ),
    _article(
        "Hot flashes and night sweats",
        "Why they happen and practical ways to cool down.",
        "Menopause",
        None,
        MENO,
        """
        What it is
        A hot flash is a sudden wave of heat over the face and chest, often with sweating and a fast heartbeat. At night they are called night sweats.

        What you can try
        - Wear light layers you can take off
        - Keep a fan and cold water nearby
        - Notice your triggers. Spicy food, hot drinks, caffeine and alcohol are common ones
        - Try slow breathing when a flash starts: in for 4, out for 6
        - Keep your bedroom cool and use cotton sheets

        See a doctor if
        - They disturb your sleep most nights
        - They affect your work or daily life

        Hormone therapy and non-hormone medicines can help. A doctor can tell you what is safe for you.
        """,
    ),
    _article(
        "Bones and heart after menopause",
        "Why these matter more now and the checks to keep up with.",
        "Menopause",
        "Menopause",
        WHO,
        """
        Why it happens
        Oestrogen helps protect your bones and heart. When it drops after menopause, bones lose strength faster and heart risk rises.

        What you can try
        - Calcium: milk, curd, paneer, ragi and til
        - Vitamin D: some morning sunlight, and ask your doctor about a test
        - Strength exercises twice a week and daily walking
        - Stop smoking if you smoke

        Keep up with these checks
        - Blood pressure, sugar and cholesterol
        - A bone density scan if your doctor advises it
        - Breast and cervical screening

        See a doctor if
        - You have any bleeding at all after menopause. This always needs checking
        """,
    ),
    _article(
        "Sleep and mood in midlife",
        "Restless nights, low moods and what helps.",
        "Menopause",
        None,
        MENO,
        """
        Why it happens
        Changing hormones, night sweats and life stress can all affect sleep and mood in your 40s and 50s.

        What you can try
        - Go to bed and wake at the same times every day
        - Avoid screens and heavy meals for an hour before bed
        - Try a breathing exercise from the Wellness tab
        - Stay active during the day, ideally outdoors
        - Talk to friends going through the same thing

        See a doctor if
        - Poor sleep lasts more than a few weeks
        - You feel low, anxious or irritable most days

        Get help now if
        - You have thoughts of harming yourself. Call Tele MANAS on 14416, free, any time
        """,
    ),
]