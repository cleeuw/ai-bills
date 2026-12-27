// The content of the comparison table. index.html holds the layout and reads this file.
// Save this file and reload index.html to see a change. Text goes between "double quotes"; write \" for a quote inside it.

// Lines of text around the table
const texts={
  title:"Frontier AI bills compared",
  intro:"Eleven U.S. bills and four other proposals, side by side.",
  progress:"Work in progress. The table is being filled in one cell at a time.",
  statusNote:"Bill statuses last checked December 24, 2026."
};

// Columns, in order. k is the short key that cells use to refer to a column. prop:true puts a column under "Proposals" instead of "U.S. bills".
const bills=[
  {k:"safe",name:"SAFE AI Act",note:"House discussion draft",url:"https://sarajacobs.house.gov/imo/media/doc/safe_ai_act.pdf"},
  {k:"mon",name:"MONITOR Act",note:"S. 5856",url:"https://www.congress.gov/bill/119th-congress/senate-bill/5856"},
  {k:"fr",name:"FRONTIER Act 2.0",note:"House discussion draft",url:"https://trahan.house.gov/uploadedfiles/frontier_2.0.pdf"},
  {k:"asi",name:"Ban ASI Act",note:"H.R. 10538, S. 5493",url:"https://www.congress.gov/bill/119th-congress/house-bill/10538"},
  {k:"rsi",name:"RSI Safety Act",note:"H.R. 11157",url:"https://www.congress.gov/bill/119th-congress/house-bill/11157"},
  {k:"vis",name:"Frontier Model Visibility Act",note:"S. 5953",url:"https://www.congress.gov/bill/119th-congress/senate-bill/5953"},
  {k:"exam",name:"Independent AI Examiner Act",note:"Senate bill, number pending",url:"https://www.kelly.senate.gov/wp-content/uploads/2026/12/Independent-AI-Examiner-Act.pdf"},
  {k:"kill",name:"AI Kill Switch Act",note:"H.R. 9917",url:"https://www.congress.gov/bill/119th-congress/house-bill/9917"},
  {k:"fair",name:"FAIR Act",note:"H.R. 11497",url:"https://www.congress.gov/bill/119th-congress/house-bill/11497"},
  {k:"sec",name:"American AI Security Act",note:"H.R. 10981",url:"https://www.congress.gov/bill/119th-congress/house-bill/10981"},
  {k:"comm",name:"AI Safety Commission Act",note:"H.R. 11453",url:"https://www.congress.gov/bill/119th-congress/house-bill/11453"},
  {k:"rmi",name:"RMI Prohibition Act",note:"Draft U.S. bill by ControlAI",url:"https://drafts.controlai.org/rmi-ban-bill",prop:true},
  {k:"miri",name:"MIRI agreement",note:"Draft international agreement",url:"https://arxiv.org/abs/2511.10783",prop:true},
  {k:"hw",name:"Hardwired pause",note:"Proposed international agreement",url:"https://hardwired-pause.ai/paper",prop:true},
  {k:"cst",name:"Conditional AI Safety Treaty",note:"Proposed international treaty",url:"https://arxiv.org/abs/2503.18956",prop:true}
];

// Rows. A cell left out of `cells` shows as an empty box.
// Status cells use events:[["date","what happened","source url"]] oldest first, instead of analysis and sources. The panel shows them newest first.
// Support cells use lists:[["heading",["name"],[["source label","url"]]]]. Sponsors and cosponsors are one list, official sponsor first.
// party:"both" or "one" sets the tint in the Support row.
// Bills with a companion list both official sponsors first. A plain string in place of the names shows as a sentence.
// Advocacy groups: only those that signed a letter of support or said in so many words that they support the bill.
// titleOnly:true shows just the verdict in the table.
// {name:"", question:"", cells:{safe:{level:0-3, verdict:"", short:"", cite:"", analysis:"", quotes:[""], sources:[["label","url"]]}}}
const rows=[
  {name:"Status",titleOnly:true,question:"How far along is it?",cells:{
    safe:{level:0,verdict:"Discussion draft",events:[
      ["November 19, 2026","Outline published","https://sarajacobs.house.gov/news/press-releases/jacobs-maloy-beyer-release-outline-for-sweeping-bipartisan-ai-safety-legislation"],
      ["December 2, 2026","Discussion draft published","https://sarajacobs.house.gov/news/press-releases/reps-sara-jacobs-celeste-maloy-don-beyer-release-discussion-draft-text-of-bold-bipartisan-ai-safety-legislation"]]},
    mon:{level:0,verdict:"Introduced",events:[
      ["December 3, 2026","Introduced in the Senate as S. 5856","https://www.congress.gov/bill/119th-congress/senate-bill/5856"],
      ["December 3, 2026","Referred to the Committee on Commerce, Science, and Transportation","https://www.congress.gov/bill/119th-congress/senate-bill/5856"]]},
    fr:{level:0,verdict:"Discussion draft",events:[
      ["July 23, 2026", "Original FRONTIER Act introduced in the House as H.R. 9925", "https://www.congress.gov/bill/119th-congress/house-bill/9925"],
      ["November 19, 2026", "Section-by-section summary of the updated bill published", "https://trahan.house.gov/news/documentsingle.aspx?DocumentID=3871"],
      ["December 16, 2026", "Discussion draft of FRONTIER Act 2.0 published", "https://trahan.house.gov/news/documentsingle.aspx?DocumentID=3886"]]},
    asi:{level:0,verdict:"Introduced",events:[
      ["September 3, 2026", "Summary published", "https://www.sanders.senate.gov/press-releases/news-sanders-casar-introduce-legislation-to-ban-artificial-superintelligence-and-temporarily-pause-advanced-ai-development/"],
      ["September 23, 2026", "Introduced in the Senate as S. 5493", "https://www.congress.gov/bill/119th-congress/senate-bill/5493"],
      ["September 23, 2026", "Senate bill referred to the Committee on Commerce, Science, and Transportation", "https://www.congress.gov/bill/119th-congress/senate-bill/5493"],
      ["September 24, 2026", "Introduced in the House as H.R. 10538", "https://www.congress.gov/bill/119th-congress/house-bill/10538"],
      ["September 24, 2026", "House bill referred to the Committee on Oversight and Government Reform", "https://www.congress.gov/bill/119th-congress/house-bill/10538"]]},
    rsi:{level:0,verdict:"Introduced",events:[
      ["November 24, 2026", "Introduced in the House as H.R. 11157", "https://www.congress.gov/bill/119th-congress/house-bill/11157"],
      ["November 24, 2026", "Referred to the Committee on Science, Space, and Technology", "https://www.congress.gov/bill/119th-congress/house-bill/11157"]]}
  }},
  {name:"Support",titleOnly:true,question:"Who is behind it?",cells:{
    safe:{level:0,verdict:"Bipartisan",party:"both",
      lists:[
      ["Sponsors",["Sara Jacobs (D-CA)","Celeste Maloy (R-UT)","Don Beyer (D-VA)"],[["Sponsors' press release, December 2, 2026","https://sarajacobs.house.gov/news/press-releases/reps-sara-jacobs-celeste-maloy-don-beyer-release-discussion-draft-text-of-bold-bipartisan-ai-safety-legislation"]]],
      ["Advocacy group support",["AISAP", "Alexander Neville Foundation", "The Alliance for Secure AI", "Americans for Responsible Innovation", "Becca Schmill Foundation", "The Carson J. Bride Effect", "Center for AI Safety (CAIS) Action Fund", "Center for Countering Digital Harm", "Center for Organizing", "Common Sense Media", "Complēre", "Demand Progress Action", "Devin J. Norring Foundation", "Digital Childhood Institute", "Encode", "Future of Life Institute", "Guardrails Action", "Humans in Control", "Issue One", "Kapor Center Advocacy", "Mothers Against Media Addiction", "National Whistleblower Center", "NTEN", "Oakland Privacy", "Oregon Consumer Justice", "Parent Coalition for Student Privacy", "Paving the Way Foundation", "Public Citizen", "QuitGPT", "Secure AI Project", "socialmediaharms.org", "The Tech Oversight Project", "Third Act", "Who Decides", "Young People's Alliance"],
        [["Coalition letter, December 11, 2026","https://ari.us/wp-content/uploads/2026/12/Coalition-Letter_-SAFE-AI-Act.pdf"],["Sponsors' press release (Future of Life Institute)","https://sarajacobs.house.gov/news/press-releases/reps-sara-jacobs-celeste-maloy-don-beyer-release-discussion-draft-text-of-bold-bipartisan-ai-safety-legislation"]]]]},
    mon:{level:0,verdict:"Democratic",party:"one",
      lists:[
      ["Sponsors",["Adam Schiff (D-CA)"],[["S. 5856 on congress.gov","https://www.congress.gov/bill/119th-congress/senate-bill/5856"]]],
      ["Advocacy group support",["Americans for Responsible Innovation","Encode"],
        [["Sponsor's press release, December 3, 2026","https://www.schiff.senate.gov/news/press-releases/news-sen-schiff-introduces-major-ai-safety-package-to-place-guardrails-on-frontier-development/"]]]]},
    fr:{level:0,verdict:"Democratic",party:"one",lists:[
      ["Sponsors", ["Lori Trahan (D-MA)"], [["Trahan's press release, December 16, 2026", "https://trahan.house.gov/news/documentsingle.aspx?DocumentID=3886"]]],
      ["Advocacy group support", "No explicit endorsements found. AVERI, Fathom and PACT AI gave favorable statements for Trahan's press release.", [["Trahan's press release, December 16, 2026", "https://trahan.house.gov/news/documentsingle.aspx?DocumentID=3886"]]]]},
    asi:{level:0,verdict:"Democratic",party:"one",lists:[
      ["Sponsors", ["Greg Casar (D-TX)", "Bernie Sanders (I-VT)", "Ro Khanna (D-CA)", "Analilia Mejia (D-NJ)", "Yassamin Ansari (D-AZ)", "Val Hoyle (D-OR)", "Stephen Lynch (D-MA)", "Jesús García (D-IL)", "Chris Deluzio (D-PA)", "Adelita Grijalva (D-AZ)", "Nydia Velázquez (D-NY)", "Alexandria Ocasio-Cortez (D-NY)", "Emily Randall (D-WA)", "Paul Tonko (D-NY)", "Patrick Ryan (D-NY)"], [["H.R. 10538 on congress.gov", "https://www.congress.gov/bill/119th-congress/house-bill/10538/cosponsors"], ["S. 5493 on congress.gov", "https://www.congress.gov/bill/119th-congress/senate-bill/5493"]]],
      ["Advocacy group support", ["Machine Intelligence Research Institute (MIRI)", "PauseAI US"], [["MIRI's position, September 23, 2026", "https://intelligence.org/2026/09/23/miris-position-on-the-ban-artificial-superintelligence-act-of-2026/"], ["PauseAI US list of supported bills", "https://www.pauseai-us.org/bills/"]]]]},
    rsi:{level:0,verdict:"Bipartisan",party:"both",lists:[
      ["Sponsors", ["Josh Gottheimer (D-NJ)", "Nathaniel Moran (R-TX)", "Brian Fitzpatrick (R-PA)"], [["H.R. 11157 on congress.gov", "https://www.congress.gov/bill/119th-congress/house-bill/11157/cosponsors"]]],
      ["Advocacy group support", ["Americans for Responsible Innovation"], [["Gottheimer's press release, November 24, 2026", "https://gottheimer.house.gov/posts/release-gottheimer-introduces-bipartisan-federal-legislation-to-make-ai-development-safer-and-more-transparent"]]]]}
  }}
];
