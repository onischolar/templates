#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if m("is_blind",d:false){()}else{meta.at("authors",default:()).map(a=>a.at("name",default:"")).filter(x=>has(x))}
  let title=m("title")
  set document(title:if has(title){title}else{none},author:authors)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:right+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:8pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:12pt,weight:"regular",style:"italic")
  set table(align:left+top)
  show table.cell:set par(leading:4pt,spacing:8pt,justify:false)
  set figure(gap:8pt)
  show figure.caption:set par(leading:4pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  let ans(c)={
    show heading:set text(size:12pt,weight:"regular",style:"italic")
    show heading:set block(above:12pt,below:5pt,sticky:true)
    c
  }
  let sec(k,l,level:1)=if has(s(k)){
    heading(level:level,l)
    ans(s(k))
    parbreak()
  }
  let bib(l)=if has(s("bibliography")){
    heading(level:1,l)
    render-bib(s("bibliography"),size:12pt,leading:4pt,entry-spacing:8pt,hanging-indent:8mm)
  }
  block(text(size:15pt,weight:"bold",[Randomized Trial Protocol]))
  if has(title){block(above:6pt,below:8pt,text(weight:"bold",title))}
  if authors.len()>0{block(authors.join(", "))}
  sec("abstract","Summary")
  if ("protocol-version","contributors","sponsor","sponsor-role","governance",).any(k=>has(s(k))){
    heading(level:1,"Administrative information")
    sec("protocol-version","Protocol version (2)",level:2)
    sec("contributors","Protocol contributors (3a)",level:2)
    sec("sponsor","Trial sponsor (3b)",level:2)
    sec("sponsor-role","Sponsor and funder roles (3c)",level:2)
    sec("governance","Trial governance (3d)",level:2)
  }
  if ("registration","protocol-sap","data-sharing","funding","conflicts","dissemination",).any(k=>has(s(k))){
    heading(level:1,"Open science")
    sec("registration","Trial registration (4)",level:2)
    sec("protocol-sap","Protocol and statistical analysis plan (5)",level:2)
    sec("data-sharing","Data sharing (6)",level:2)
    sec("funding","Funding (7a)",level:2)
    sec("conflicts","Conflicts of interest (7b)",level:2)
    sec("dissemination","Dissemination policy (8)",level:2)
  }
  if ("background","comparator-rationale","objectives",).any(k=>has(s(k))){
    heading(level:1,"Introduction")
    sec("background","Background and rationale (9a)",level:2)
    sec("comparator-rationale","Comparator rationale (9b)",level:2)
    sec("objectives","Objectives (10)",level:2)
  }
  if ("ppi","trial-design",).any(k=>has(s(k))){
    heading(level:1,"Methods: Patient and public involvement, trial design")
    sec("ppi","Patient and public involvement (11)",level:2)
    sec("trial-design","Trial design (12)",level:2)
  }
  if ("setting","eligibility","site-eligibility","intervention","discontinuation","adherence","concomitant-care","outcomes","harms","timeline","sample-size","recruitment",).any(k=>has(s(k))){
    heading(level:1,"Methods: Participants, interventions, and outcomes")
    sec("setting","Trial setting (13)",level:2)
    sec("eligibility","Participant eligibility (14a)",level:2)
    sec("site-eligibility","Site and intervention-provider eligibility (14b)",level:2)
    sec("intervention","Intervention and comparator (15a)",level:2)
    sec("discontinuation","Discontinuation or modification (15b)",level:2)
    sec("adherence","Adherence (15c)",level:2)
    sec("concomitant-care","Concomitant care (15d)",level:2)
    sec("outcomes","Outcomes (16)",level:2)
    sec("harms","Harms (17)",level:2)
    sec("timeline","Participant timeline (18)",level:2)
    sec("sample-size","Sample size (19)",level:2)
    sec("recruitment","Recruitment (20)",level:2)
  }
  if ("sequence","randomization","concealment","implementation","blinded-persons","blinding","unblinding",).any(k=>has(s(k))){
    heading(level:1,"Methods: Assignment of interventions")
    sec("sequence","Sequence generation (21a)",level:2)
    sec("randomization","Randomization type (21b)",level:2)
    sec("concealment","Allocation concealment (22)",level:2)
    sec("implementation","Implementation (23)",level:2)
    sec("blinded-persons","Who will be blinded (24a)",level:2)
    sec("blinding","How blinding is achieved (24b)",level:2)
    sec("unblinding","Unblinding (24c)",level:2)
  }
  if ("collection","retention","data-management","statistics","analysis-population","missing-data","extra-analyses",).any(k=>has(s(k))){
    heading(level:1,"Methods: Data collection, management, and analysis")
    sec("collection","Data collection (25a)",level:2)
    sec("retention","Retention and follow-up (25b)",level:2)
    sec("data-management","Data management (26)",level:2)
    sec("statistics","Statistical methods (27a)",level:2)
    sec("analysis-population","Analysis populations (27b)",level:2)
    sec("missing-data","Missing data (27c)",level:2)
    sec("extra-analyses","Additional analyses (27d)",level:2)
  }
  if ("dmc","interim","monitoring",).any(k=>has(s(k))){
    heading(level:1,"Methods: Monitoring")
    sec("dmc","Data monitoring committee (28a)",level:2)
    sec("interim","Interim analyses and stopping (28b)",level:2)
    sec("monitoring","Trial monitoring (29)",level:2)
  }
  if ("ethics","amendments","consent","additional-consent","confidentiality","care",).any(k=>has(s(k))){
    heading(level:1,"Ethics")
    sec("ethics","Research ethics approval (30)",level:2)
    sec("amendments","Protocol amendments (31)",level:2)
    sec("consent","Consent or assent (32a)",level:2)
    sec("additional-consent","Additional consent (32b)",level:2)
    sec("confidentiality","Confidentiality (33)",level:2)
    sec("care","Ancillary and post-trial care (34)",level:2)
  }
  if has(s("body")){ans(s("body"))}
  sec("acknowledgements","Acknowledgments")
  bib("References")
  sec("appendix","Appendix")
}
