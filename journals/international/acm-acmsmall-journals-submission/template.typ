#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let m(k, default:"") = {
    let v = meta.at(k, default:default)
    if v == none {default} else {v}
  }
  let s(k)=slots.at(k,default:none)
  let small=m("format",default:"manuscript")=="acmsmall"
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let body-font=("Linux Libertine O",)+latin-serif
  let head-font=("Linux Biolinum O",)+latin-sans
  let sz=if small{10pt}else{9pt}
  let lead=if small{2pt}else{4.7pt}
  let title=m("title")
  let submission-id=if blind{m("submission_id")}else{""}
  let running=m("running_title")
  let short-authors=if authors.len()==0{""}else{
    let words=authors.first().at("name",default:"").split(" ").filter(has)
    let name=if words.len()>0{words.last()}else{""}
    if authors.len()>1{name+" et al."}else{name}
  }
  set document(title:title,author:authors.map(a=>a.at("name",default:"")))
  set page(width:if small{6.75in}else{8.5in},height:if small{10in}else{11in},margin:if small{(left:45.8pt,right:45.8pt,top:83pt,bottom:68pt)}else{(inside:73.5pt,outside:110pt,top:94.4pt,bottom:100.5pt)},
    header:context {
      let n=counter(page).get().first()
      let folio=if small and not blind and has(m("article_number")){str(m("article_number"))+":"+str(n)}else{str(n)}
      if n>1 and (has(title) or has(s("body"))) {
        set text(font:head-font,size:8pt)
        if calc.odd(n) {
          align(right, [#if has(submission-id){[Submission ID: #submission-id];h(1em)} #if has(running){running} #h(1em) #folio])
        } else {
          align(left,[#folio #h(1em) #if has(submission-id){[Submission ID: #submission-id]}else{short-authors}])
        }
      }
    },
    footer:context {
      if not small and has(title) {align(center,text(size:7pt,counter(page).display("1")))}
      if small and not blind and has(m("publication_line")) {align(right,text(size:8pt,m("publication_line")))}
    })
  set text(font:body-font,size:sz,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:10pt,all:false),leading:lead,spacing:lead,justify:true)
  set par.line(numbering:if small or m("line_numbers",default:"auto")=="off"{none}else{n=>text(str(n),size:6pt,fill:red)},number-clearance:17pt,numbering-scope:"document")
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  let orgs(a)={
    let xs=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if xs.len()>0{xs}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  }
  if has(submission-id) {block(width:100%,below:6pt,text(size:8pt,[Submission ID: #submission-id]))}
  if has(title) {
    block(width:100%,below:12pt,text(font:head-font,size:if small{14.4pt}else{12pt},weight:"bold",title))
  }
  if has(m("subtitle")) {block(width:100%,below:12pt,text(font:head-font,size:if small{12pt}else{11pt},m("subtitle")))}
  if blind and has(title) { block(above:2pt,below:9pt,text(font:head-font,size:11pt,[ANONYMOUS AUTHOR(S)])) }
  if not blind and authors.len()>0 {
    for a in authors {
      let unit=orgs(a)
      block(width:100%,below:3pt,{
        set par(first-line-indent:0pt,leading:2pt,justify:false)
        text(font:head-font,size:if small{12pt}else{11pt},upper(a.at("name",default:"")))
        if unit.len()>0 {[, #unit.join("; ")]}
      })
    }
    v(8pt)
  }
  if has(s("abstract")) {
    block(width:100%,above:6pt,below:7pt,text(size:if small{9pt}else{8pt},s("abstract")))
  }
  if has(m("ccs_concepts")) {
    block(above:5pt,below:5pt,text(size:if small{9pt}else{8pt},[*CCS Concepts:* #m("ccs_concepts")]))
  }
  if m("keywords_list",default:()).len()>0 {
    block(above:5pt,below:5pt,text(size:if small{9pt}else{8pt},[Additional Key Words and Phrases: #m("keywords_list",default:()).join(", ")]))
  }
  if not blind and has(m("reference_format")) {
    block(width:100%,above:6pt,below:7pt,text(size:if small{9pt}else{8pt},[*ACM Reference Format:*\ #m("reference_format")]))
  }
  if not blind and authors.len()>0 {
    let details=authors.map(a=>{
      let mail=a.at("email",default:"")
      let units=orgs(a)
      let orcid=a.at("orcid",default:"")
      ([#a.at("name",default:"")],if has(mail){mail}else{none},..units,if has(orcid){orcid}else{none}).filter(has).join(", ")
    })
    footnote(numbering:_=>"",[*Authors’ Contact Information:* #details.join("; ") #if has(s("author-note")){parbreak();s("author-note")}#if has(s("contact-details")){parbreak();s("contact-details")}#if has(m("rights_notice")){parbreak();m("rights_notice")}])
    counter(footnote).update(0)
  }
  show footnote.entry:set text(size:8pt)
  set heading(numbering:"1.1")
  show heading:set text(font:head-font,weight:"bold",size:if small{11pt}else{9pt})
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,justify:false,leading:2pt)
  show heading.where(level:1).or(heading.where(level:2)):set block(above:if small{9pt}else{10pt},below:if small{4pt}else{5pt},sticky:true)
  show heading.where(level:3):it=>context emph[#if it.numbering!=none {counter(heading).display(it.numbering)} #it.body. ]
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none)
  show heading.where(level:4):it=>emph[#it.body. ]
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):it=>emph[#it.body. ]
  set figure(gap:7pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:if small{9pt}else{8pt})
  show figure.where(kind:image):set figure(supplement:[Fig.]) if not small
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:9pt,below:9pt)
  set math.equation(numbering:"(1)")
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4,5,6,7,8,9))}
  if not blind and has(s("author-contributions")){heading(numbering:none,[Author Contributions]);s("author-contributions")}
  if not blind and has(s("acknowledgements")){heading(numbering:none,[Acknowledgments]);s("acknowledgements")}
  if has(s("ai-use")){heading(numbering:none,[AI Use Disclosure]);s("ai-use")}
  if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:8pt,leading:if small{2pt}else{4.45pt},entry-spacing:if small{2pt}else{4.45pt},hanging-indent:14pt)
  }else if has(s("bib_manual")){
    heading(numbering:none,[References]);s("bib_manual")
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    oni-run-in-headings(s("appendix"),levels:(3,4,5,6,7,8,9))
  }
  if not blind and has(m("received_dates")){block(above:8pt,text(size:8pt,m("received_dates")))}
}
