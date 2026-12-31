#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>{
    let v=u.at("name_en",default:"")
    if has(v){v}else{u.at("name",default:"")}
  }).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let common=orgs.len()==1 and authors.all(a=>units(a).len()==1)
  let emails=authors.map(a=>a.at("email",default:"")).filter(has)
  let shared-domain=common and emails.len()==authors.len() and emails.len()>0 and emails.all(e=>e.split("@").len()==2) and emails.map(e=>e.split("@").last()).dedup().len()==1
  let email-line=if shared-domain{
    emails.map(e=>e.split("@").first()).join(", ")+ "@" + emails.first().split("@").last()
  }else if emails.len()!=authors.len(){authors.filter(a=>has(a.at("email",default:""))).map(a=>a.name+": "+a.email).join("; ")}else{emails.join(", ")}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(top:.75in,bottom:1in,x:.75in),columns:2,numbering:none)
  set columns(gutter:.2in)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(justify:true,first-line-indent:(amount:.25in,all:false),leading:2pt,spacing:2pt)
  show link: it=>{
    show regex("\\S{30,}"):x=>x.text.clusters().chunks(8).map(s=>s.join()).join(sym.zws)
    it.body
  }
  let nums(..a)={
    let n=a.pos().slice(1)
    if n.len()==1{numbering("I.",n.first())}
    else if n.len()==2{numbering("Ia.",..n)}
    else if n.len()==3{numbering("Iai.",..n)}
    else{numbering("1.1",..n)}
  }
  set heading(numbering:nums)
  show heading.where(level:1):set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:10pt,weight:"bold")
  show heading.where(level:1):smallcaps
  show heading.where(level:2):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:3):set text(size:10pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:4pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"I")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption: c=>context align(center,block(sticky:c.kind==table,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if c.numbering!=none{text(size:10pt,upper[#c.supplement #c.counter.display(c.numbering)]);linebreak()}
    text(size:8pt,smallcaps(c.body))
  }))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show raw.where(block:true):set block(above:6pt,below:6pt)
  let front={
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(center,block(below:11pt,text(size:24pt,meta.title)))
    if authors.len()>0{
      align(center,text(size:11pt,authors.map(a=>a.name).join(", ",last:" and ")))
      if common{align(center,text(size:10pt,(orgs.first(),email-line).filter(has).join(", ")))}
      else if has(email-line){align(center,text(size:10pt,email-line))}
    }
  }
  context place(top+left,scope:"parent",float:true,clearance:20pt,block(width:100%,front))
  if has(s("abstract")){block(above:0pt,below:10pt,{
    set text(size:10pt,weight:"bold")
    set par(first-line-indent:0pt,leading:2pt)
    [#emph[Abstract] - #s("abstract")]
  })}
  if meta.keywords_list.len()>0{block(below:10pt,{
    set par(first-line-indent:0pt)
    [#emph[Index Terms] - #meta.keywords_list.sorted(key:k=>lower(k)).join(", ")]
  })}
  s("body");s("figures");s("tables");s("figure-legends")
  if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
  let ack=s(if blind{"anonymous-acknowledgements"}else{"acknowledgements"})
  let fund=if blind{""}else{meta.at("funding",default:"")}
  if has(ack) or has(fund) or has(s("ai-disclosure")){
    heading(numbering:none)[Acknowledgment]
    if has(ack){ack}
    if has(fund){parbreak();fund}
    if has(s("ai-disclosure")){parbreak();s("ai-disclosure")}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:0pt,hanging-indent:.25in)}else{s("bib_manual")}
  }
  let extra-info(a)=(if common{()}else{units(a)})+("department","location","address","present_address","note","orcid").map(k=>a.at(k,default:"")).filter(has)
  if not blind and (authors.any(a=>extra-info(a).len()>0 or a.at("corresponding",default:false)) or has(s("author-information")) or has(s("author-note")) or has(s("title-note"))){
    heading(numbering:none)[Author Information]
    for a in authors{
      let info=extra-info(a).filter(has)
      if info.len()>0 or a.at("corresponding",default:false){[#a.name#if a.at("corresponding",default:false){[ (corresponding author)]}#if info.len()>0{[, #info.join(", ")]}.];parbreak()}
    }
    s("author-information");s("author-note");s("title-note")
  }
}
