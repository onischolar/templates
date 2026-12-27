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
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:20mm,right:24.9mm),numbering:none,footer:context{
    set text(size:9pt)
    align(right,[Page #counter(page).display() of #counter(page).final().first()])
    align(left,[MRC Template for a Data Management Plan, v01, 1 April 2024])
  })
  set text(font:("Arial",)+latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:12pt,below:5pt)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:6):set text(size:11pt,weight:"regular",style:"italic")
  set table(align:left+top)
  show table.cell:set par(leading:2pt,spacing:6pt,justify:false)
  set figure(gap:8pt)
  show figure.caption:set par(leading:2pt,justify:false)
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
    render-bib(s("bibliography"),size:11pt,leading:2pt,entry-spacing:6pt,hanging-indent:8mm)
  }
  set document(title:if has(title){title}else{[MRC Data Management Plan]})
  block(text(size:12pt,weight:"bold",[Medical Research Council (MRC) – Data Management Plan]))
  if has(title){heading("0. Proposal name");title}
  if authors.len()>0{
    block(above:6pt,authors.join(", "))
  }
  if ("study-type","data-types","format-scale",).any(k=>has(s(k))){
    heading(level:1,"1. Description of the data")
    sec("study-type","1.1 Type of study",level:2)
    sec("data-types","1.2 Types of data",level:2)
    sec("format-scale","1.3 Format and scale of the data",level:2)
  }
  if ("sources","quality","consent",).any(k=>has(s(k))){
    heading(level:1,"2. Data collection / generation")
    sec("sources","2.1 Sources of data",level:2)
    sec("quality","2.2 Data quality and standards",level:2)
    sec("consent","2.3 Consent for data sharing and re-use",level:2)
  }
  if ("management","metadata","preservation",).any(k=>has(s(k))){
    heading(level:1,"3. Data management, documentation and curation")
    sec("management","3.1 Managing, storing and curating data",level:2)
    sec("metadata","3.2 Metadata standards and data documentation",level:2)
    sec("preservation","3.3 Data preservation strategy and standards",level:2)
  }
  if ("security-standards","security-risks",).any(k=>has(s(k))){
    heading(level:1,"4. Data security and confidentiality")
    sec("security-standards","4.1 Formal information/data security standards",level:2)
    sec("security-risks","4.2 Main risks to data security and how they will be managed",level:2)
  }
  if ("suitability","discovery","governance","exclusive-use","restrictions","regulation","overseas",).any(k=>has(s(k))){
    heading(level:1,"5. Data sharing and access")
    sec("suitability","5.1 Suitability for sharing",level:2)
    sec("discovery","5.2 Discovery by potential users of the research data",level:2)
    sec("governance","5.3 Governance of access",level:2)
    sec("exclusive-use","5.4 The study team’s exclusive use of the data",level:2)
    sec("restrictions","5.5 Restrictions or delays to sharing, with planned actions to limit such restrictions",level:2)
    sec("regulation","5.6 Regulation of responsibilities of users",level:2)
    sec("overseas","5.7 Working with overseas collaborators or data users",level:2)
  }
    sec("responsibilities","6. Responsibilities",level:1)
    let policies=(
      ("policy-management","Data Management Policy & Procedures"),
      ("policy-security","Data Security Policy"),
      ("policy-sharing","Data Sharing Policy"),
      ("policy-institution","Institutional Information Policy"),
      ("policy-other","Other"),
    )
    if has(s("policies")) or policies.any(r=>has(s(r.first()))){
      heading("7. Relevant institutional, departmental or study policies on data sharing and data security")
      if policies.any(r=>has(s(r.first()))){
        table(columns:(36%,64%),align:left+top,inset:4pt,stroke:.5pt+black,
          table.header(strong("Policy"),strong("URL or Reference")),
          ..policies.map(r=>(r.last(),[#s(r.first())])).flatten())
      }
      if has(s("policies")){ans(s("policies"))}
    }
    sec("dmp-author","8. Author of this Data Management Plan",level:1)
  sec("abstract","Summary")
  if has(s("body")){ans(s("body"))}
  sec("acknowledgements","Acknowledgments")
  bib("References")
  sec("appendix","Appendix")
}
