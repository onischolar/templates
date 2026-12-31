#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("use-of-ai": slots.at("use-of-ai-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("ethical-statement", "ethical-statement-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let blind=meta.is_blind
  let review=blind or meta.at("ijcai_submission",default:false)
  let authors=if blind {()} else {meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let affiliations(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let units=authors.map(affiliations).flatten().dedup()
  let complex=units.len()>1 and (units.len()!=authors.len() or authors.any(a=>affiliations(a).len()!=1))
  let symbol(_)="*"
  let has-note=not blind and "author-note" in slots
  let name(a)=[#a.name#if complex {
    super(affiliations(a).map(p=>str(units.position(u=>u==p)+1)).join(","))
  }#if has-note and a==authors.first() {super("*")}]
  let mail=authors.filter(a=>a.at("email",default:"")!="" and
    (not meta.at("contact_only",default:false) or a.at("corresponding",default:false)))
  let glue=if authors.len()>2 {", "}else{" "}
  let names=authors.map(name).join(glue,last:if authors.len()>2 {", and "}else{" and "})
  set page(paper:"us-letter",columns:2,margin:(left:54pt,right:54pt,top:54pt,bottom:90pt),header:none,footer:none)
  set columns(gutter:18pt)
  set text(font:latin-serif,lang:meta.lang_code,size:10pt,top-edge:.9em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:1em,all:false),justify:true,leading:2pt,spacing:2pt)
  show regex("\\S{35,}"): t=>t.text.clusters().chunks(7).map(x=>x.join("")).join(sym.zws)
  let ruler=if review {n=>text(font:latin-sans,size:7pt,str(n))}else{none}
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:2):set block(above:8pt,below:3pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:3):set block(above:6pt,below:1pt)
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true):set block(above:7pt,below:7pt)
  set footnote.entry(clearance:9pt,gap:3pt,separator:line(length:60pt,stroke:.4pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  show footnote.entry:set par.line(numbering:none)
  show raw:set text(font:mono-stack,size:9pt)
  show raw.where(block:true): oni-raw-block
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0 {.5pt}else{none},bottom:if y==0 {.5pt}else{none}))
  show table:set text(size:9pt)
  show table: it=>align(center,block(breakable:true,stroke:(bottom:.5pt),it))
  show table:set par(first-line-indent:0pt,leading:2pt)
  set figure(gap:4pt)
  show figure:set par.line(numbering:none)
  show figure.where(kind:image):set block(above:18pt,below:18pt)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:table):set block(above:18pt,below:18pt)
  show figure.where(kind:table):set figure.caption(separator:[: ])
  show figure:f=>if f.kind in ("example","theorem","definition","lemma","corollary","proposition") {
    show regex("^\\."):p=>text(style:"normal",weight:"bold",p)
    show strong: mark=>{
      let parts=mark.body.fields().at("children",default:())
      let suffix=parts.at(-1,default:[]).fields().at("children",default:())
      if suffix.at(0,default:[])==[.] and suffix.len()>2 {
        let prefix=parts.slice(0,-1).join()
        text(style:"normal",weight:"bold",prefix)
        text(style:"normal",weight:"regular")[ (#suffix.slice(2).join())]
      }else{text(style:"normal",weight:"bold",mark.body)}
    }
    set text(style:"italic")
    block(above:4pt,below:4pt,f)
  }else if f.kind=="proof" {
    show strong:_=>text(style:"italic",weight:"regular")[Proof]
    block(above:4pt,below:4pt,f)
  }else{f}
  let front={
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    set par.line(numbering:none)
    v(45pt)
    align(center,block(text(size:14pt,weight:"bold",meta.title)))
    v(10pt)
    if blind {
      for x in (meta.at("paper_id",default:""),meta.at("subject_areas",default:"")).filter(x=>x!="") {
        align(center,block(text(size:12pt,x)))
      }
    }else if authors.len()>0 {
      align(center,block(text(size:12pt,weight:"bold",names)))
      v(3.6pt)
      for (i,u) in units.enumerate() {
        align(center,block(text(size:12pt)[#if complex {super(str(i+1))}#u]))
      }
      if mail.len()>0 {
        v(3.6pt)
        align(center,block(text(size:12pt,mail.map(a=>link("mailto:"+a.email,a.email)).join(", "))))
      }
    }
  }
  context {
    let height=measure(block(width:504pt,front),width:504pt).height
    if height>560pt {set page(columns:1);front}
    else {
      place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,{
        front
        v(calc.max(10pt,162pt-height))
      }))
    }
  }
  if has-note {
    show footnote: note=>if note.numbering==symbol {[]}else{note}
    block(height:0pt,above:0pt,below:0pt,footnote(numbering:symbol,slots.at("author-note")))
    counter(footnote).update(0)
  }
  set par.line(numbering:ruler,number-margin:left,number-clearance:10pt)
  if "abstract" in slots {
    pad(x:18pt,block(above:0pt,below:9pt,{
      align(center,block(sticky:true,text(size:12pt,weight:"bold")[Abstract]))
      v(2.5pt)
      set par(first-line-indent:0pt)
      slots.abstract
    }))
  }
  let flow(doc,appendix:false)={
    show heading.where(level:3):set heading(numbering:none)
    if appendix {counter(heading).update(0)}
    set heading(numbering:if appendix {"A.1"}else{"1.1"})
    let nodes=doc.fields().at("children",default:(doc,))
    let titled=none
    let run=[]
    let started=false
    let paragraph(head,body)={
      block(above:4pt,below:0pt,height:0pt,sticky:true,{show heading:_=>[];head})
      block(above:0pt,{set par(first-line-indent:0pt);[#strong[#head.body.]#h(1em)#body]})
    }
    for it in nodes {
      if it.func()==heading and it.at("depth",default:it.at("level",default:1))>=4 {
        if titled!=none {paragraph(titled,run)}
        titled=it;run=[];started=false
      }else if titled==none {it}
      else if it.func()==heading or (started and it.func()==parbreak) {
        paragraph(titled,run);titled=none;run=[];started=false
        if it.func()==heading {it}
      }else if it.func()!=parbreak and (started or repr(it.func())!="space") {started=true;run+=it}
    }
    if titled!=none {paragraph(titled,run)}
  }
  flow(slots.body)
  if "appendix" in slots {
    let data=slots.appendix
    if not (data.fields().at("children",default:(data,))).any(x=>x.func()==heading and x.at("depth",default:x.at("level",default:1))==1) {
      flow([#heading(level:1)[Appendix]#data],appendix:true)
    }else{flow(data,appendix:true)}
  }
  for (key,title,allowed) in (
    ("ethical-statement",[Ethical Statement],true),
    ("acknowledgements",[Acknowledgments],not blind),
    ("contribution-statement",[Contribution Statement],not blind),
    ("use-of-ai",[Use of AI],true),
  ) {
    if allowed and key in slots {heading(numbering:none,title);slots.at(key)}
  }
  if slots.bibliography!=none {
    heading(numbering:none)[References]
    render-bib(slots.bibliography)
  }
}
