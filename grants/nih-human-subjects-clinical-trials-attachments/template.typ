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
  set page(paper:"us-letter",margin:.5in,numbering:"1",number-align:right+bottom)
  set text(font:latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:11pt,weight:"regular",style:"italic")
  set table(align:left+top)
  show table.cell:set par(leading:3pt,spacing:6pt,justify:false)
  set figure(gap:8pt)
  show figure.caption:set par(leading:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  let ans(c)={
    show heading:set text(size:11pt,weight:"regular",style:"italic")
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
    render-bib(s("bibliography"),size:11pt,leading:3pt,entry-spacing:6pt,hanging-indent:8mm)
  }
  set page(numbering:none,header:none,footer:none)
  let mode=m("attachment",d:"protection")
  if not has(s("body")) and has(title){block(text(weight:"bold",title))}
  if mode=="materials"{
    heading("Human specimens or data explanation")
    sec("provider","Provider and role",level:2)
    sec("identifiers","Identifiers",level:2)
    sec("access","Access to subject identities",level:2)
    sec("privacy","Privacy and confidentiality",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="lifespan"{
    heading("Inclusion of Individuals Across the Lifespan")
    sec("age-rationale","Age range and scientific or ethical justification",level:2)
    sec("children","Inclusion or exclusion of children",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="inclusion"{
    heading("Inclusion of Women and Minorities")
    sec("inclusion-plan","Composition and inclusion plan",level:2)
    sec("inclusion-justification","Scientific and ethical justification",level:2)
    sec("analysis","Analysis of relevant differences",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="recruitment"{
    heading("Recruitment and Retention Plan")
    sec("recruitment","Recruitment methods",level:2)
    sec("retention","Retention strategies",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="timeline"{
    heading("Study Timeline")
    sec("timeline","Timeline and milestones",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="protection"{
    heading("Protection of Human Subjects")
    sec("risk","1. Risks to Human Subjects",level:2)
    sec("adequacy","2. Adequacy of Protection Against Risks",level:2)
    sec("benefits","3. Potential Benefits of the Proposed Research to Research Participants and Others",level:2)
    sec("importance","4. Importance of the Knowledge to be Gained",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="exempt"{
    heading("Human Subjects Research Claiming Exemptions")
    sec("exemption","Exemption category and justification",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="monitoring"{
    heading("Data and Safety Monitoring Plan")
    sec("monitoring","Monitoring procedures and frequency",level:2)
    sec("review","Review of data and safety",level:2)
    sec("reporting","Reporting adverse events and problems",level:2)
    sec("oversight","Monitoring oversight",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="team"{
    heading("Overall Structure of the Study Team")
    sec("team","Roles, responsibilities and study organization",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="statistics"{
    heading("Statistical Design and Power")
    sec("statistical-design","Statistical design",level:2)
    sec("power","Sample size and power",level:2)
    sec("statistical-analysis","Analysis of outcomes",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="dissemination"{
    heading("Dissemination Plan")
    sec("registration","Registration and reporting of results",level:2)
    sec("consent","Consent document statement",level:2)
    sec("compliance","Compliance with dissemination requirements",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="delayed"{
    heading("Delayed Onset Study Justification")
    sec("delayed-onset","Justification of delayed onset",level:2)
    sec("dissemination","Dissemination plan when required",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else if mode=="other"{
    heading("Other Clinical Trial-related Attachments")
    sec("other","Other requested documentation",level:2)
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    if has(s("bibliography")){bib("References")}
  }
  else {
    if ("provider","identifiers","access","privacy",).any(sk=>has(s(sk))){heading("Human specimens or data explanation")
      sec("provider","Provider and role",level:2)
      sec("identifiers","Identifiers",level:2)
      sec("access","Access to subject identities",level:2)
      sec("privacy","Privacy and confidentiality",level:2)
    }
    if ("age-rationale","children",).any(sk=>has(s(sk))){heading("Inclusion of Individuals Across the Lifespan")
      sec("age-rationale","Age range and scientific or ethical justification",level:2)
      sec("children","Inclusion or exclusion of children",level:2)
    }
    if ("inclusion-plan","inclusion-justification","analysis",).any(sk=>has(s(sk))){heading("Inclusion of Women and Minorities")
      sec("inclusion-plan","Composition and inclusion plan",level:2)
      sec("inclusion-justification","Scientific and ethical justification",level:2)
      sec("analysis","Analysis of relevant differences",level:2)
    }
    if ("recruitment","retention",).any(sk=>has(s(sk))){heading("Recruitment and Retention Plan")
      sec("recruitment","Recruitment methods",level:2)
      sec("retention","Retention strategies",level:2)
    }
    if ("timeline",).any(sk=>has(s(sk))){heading("Study Timeline")
      sec("timeline","Timeline and milestones",level:2)
    }
    if ("risk","adequacy","benefits","importance",).any(sk=>has(s(sk))){heading("Protection of Human Subjects")
      sec("risk","1. Risks to Human Subjects",level:2)
      sec("adequacy","2. Adequacy of Protection Against Risks",level:2)
      sec("benefits","3. Potential Benefits of the Proposed Research to Research Participants and Others",level:2)
      sec("importance","4. Importance of the Knowledge to be Gained",level:2)
    }
    if ("exemption",).any(sk=>has(s(sk))){heading("Human Subjects Research Claiming Exemptions")
      sec("exemption","Exemption category and justification",level:2)
    }
    if ("monitoring","review","reporting","oversight",).any(sk=>has(s(sk))){heading("Data and Safety Monitoring Plan")
      sec("monitoring","Monitoring procedures and frequency",level:2)
      sec("review","Review of data and safety",level:2)
      sec("reporting","Reporting adverse events and problems",level:2)
      sec("oversight","Monitoring oversight",level:2)
    }
    if ("team",).any(sk=>has(s(sk))){heading("Overall Structure of the Study Team")
      sec("team","Roles, responsibilities and study organization",level:2)
    }
    if ("statistical-design","power","statistical-analysis",).any(sk=>has(s(sk))){heading("Statistical Design and Power")
      sec("statistical-design","Statistical design",level:2)
      sec("power","Sample size and power",level:2)
      sec("statistical-analysis","Analysis of outcomes",level:2)
    }
    if ("registration","consent","compliance",).any(sk=>has(s(sk))){heading("Dissemination Plan")
      sec("registration","Registration and reporting of results",level:2)
      sec("consent","Consent document statement",level:2)
      sec("compliance","Compliance with dissemination requirements",level:2)
    }
    if ("delayed-onset","dissemination",).any(sk=>has(s(sk))){heading("Delayed Onset Study Justification")
      sec("delayed-onset","Justification of delayed onset",level:2)
      sec("dissemination","Dissemination plan when required",level:2)
    }
    if ("other",).any(sk=>has(s(sk))){heading("Other Clinical Trial-related Attachments")
      sec("other","Other requested documentation",level:2)
    }
    if has(s("body")){ans(s("body"))}
    if has(s("abstract")){ans(s("abstract"))}
    bib("References")
  }
}
