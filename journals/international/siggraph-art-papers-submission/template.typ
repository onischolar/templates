#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("ethics-considerations", "anonymous-ethics-considerations"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let b=meta.is_blind
  let mode=meta.at("export_file",default:"complete")
  let g(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let authors=if b{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let face=("Linux Libertine O",)+latin-serif
  let sans=("Linux Biolinum O",)+latin-sans
  let line-pref=g("line_numbers")
  let numbered=if line-pref=="on"{true}else if line-pref=="off"{false}else{b}
  let running-title=if has(g("running_title")){g("running_title")}else{meta.title}
  let running-authors=if b{[Anonymous Author(s)]}else if has(g("running_authors")){g("running_authors")}else{names.join(", ")}
  let hdr=context if here().page()>1{
    set text(font:face,size:9pt)
    set par(first-line-indent:0pt,justify:false)
    if calc.odd(here().page()){running-title}
    else{align(right,running-authors)}
  }
  let footer=context {
    set text(size:7pt)
    grid(columns:(1fr,auto),[ #if has(g("submission_id")) { [Paper ID: #g("submission_id")] } ],str(counter(page).get().first()))
  }
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:(inside:73.5pt,outside:110pt,top:94.4pt,bottom:100.5pt),binding:left,columns:1,
    header:hdr,header-ascent:16pt,footer:footer,footer-descent:10pt,numbering:none)
  set text(font:face,size:9pt,lang:"en",hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:10pt,leading:4.7pt,spacing:4.7pt,justify:true)
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")
  let art-item(f)=context {
    let p=oni-parts(f)
    let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none {f.body}else{p.body},title:if p!=none {p.title}else if f.caption!=none {f.caption.body},translated:if p!=none {p.translated},note:if p!=none {p.note},footnotes:if p!=none {p.footnotes})
    pdf.artifact([#metadata(item)<art-paper-art>])
  }
  let collect(doc,hidden:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>{
      art-item(f)
      if not hidden {
        context block(width:100%,above:4pt,below:4pt)[#f.supplement #if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))} is supplied separately.]
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<art-paper-art>#if not hidden{block(width:100%)[Table supplied separately.]}])
    if hidden {
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<art-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let replay()=context{
    for (i,x) in query(<art-paper-art>).map(m=>m.value).enumerate(){
      if i>0 {pagebreak(weak:true)}
      let cap=if has(x.num) or has(x.title) {block(width:100%,sticky:x.kind==table,above:5pt,below:5pt)[#if has(x.supplement){x.supplement;[ ]}#if has(x.num){x.num;[. ]}#x.title]}
      if x.kind==table {cap;x.body}
      else {align(center,x.body);cap}
      if has(x.translated){x.translated}
      if has(x.note){x.note}
      if has(x.footnotes){x.footnotes}
    }
  }
  let front={
    set par(first-line-indent:0pt,leading:5.4pt,spacing:2pt,justify:false)
    let titre=text(meta.title,font:sans,size:12pt,weight:"bold")
    titre
    if has(g("subtitle")){
      let sub=text(g("subtitle"),font:sans,size:11pt)
      linebreak()
      sub
    }
    v(8pt)
    if b{
      text([ANONYMOUS AUTHOR(S)],font:sans,size:10.9pt)
    }else{
      for a in authors{
        block(above:3pt,below:3pt,{
          text(upper(a.name),font:sans,size:10.9pt)
          if has(unit(a)){[, #unit(a)]}
        })
      }
    }
  }
  if mode!="supplement" {front;v(11pt)}
  set par.line(numbering:if numbered and mode!="supplement"{n=>text(str(n),size:6pt,fill:red)}else{none},number-clearance:15pt,numbering-scope:"document")
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:x=>context{
    let l=x.level
    let lead=if x.numbering==none{[]}else{[#counter(heading).display(x.numbering)#h(1em)]}
    if l>=3{
      text([#lead#x.body. ],font:sans,size:9pt,style:"italic")
    }else{
      block(above:10pt,below:5pt,sticky:true,{
        set par(first-line-indent:0pt,justify:false)
        text([#lead#x.body],font:sans,size:9pt,weight:"bold")
      })
    }
  }
  let section(t,x)={heading(t,numbering:none);if mode=="main"{collect(x)}else{x}}
  let body-front()={
  if has(slot("abstract")){
    block(above:8pt,below:8pt,{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:4.5pt)
      if mode=="complete"{slots.abstract}else{collect(slots.abstract,hidden:mode=="supplement")}
    })
  }
  let front-label(t,x)=block(above:5pt,below:5pt,{
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:4.5pt,justify:false)
    strong(t)
    h(0.3em)
    x
  })
  if has(g("ccs_concepts")){front-label([CCS Concepts:],g("ccs_concepts"))}
  if meta.keywords_list.len()>0{front-label([Additional Key Words and Phrases:],meta.keywords_list.join(", "))}

  if not b{
    let contact=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name: #link("mailto:"+a.email,a.email)])
    if contact.len()>0{front-label([Author contacts:],contact.join("; "))}
  }

  }
  show figure.caption:set text(font:sans,size:8pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show raw:set text(font:mono-stack)
  let run(c)={
    let h=false
    for x in c.at("children",default:(c,)){
      if x.func()==heading and x.depth in (3,4){parbreak();x;h=true}
      else if not h or x.func() not in (parbreak,linebreak){x;h=false}
    }
  }
  if mode!="supplement" {body-front()}
  let content-source()={
    run(slots.body)
    if has(slot("figures")){slot("figures")}
    if has(slot("tables")){slot("tables")}
    for k in ("ethics-considerations",if b{"data-availability-blind"}else{"data-availability"},"ai-use"){if has(slot(k)){slot(k)}}
    if has(slot("appendix")){
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      slot("appendix")
    }
  }
  if mode=="supplement" {
    heading(numbering:none)[Supplementary figures and tables]
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<art-hidden-note>).any(m=>m.value==e.note.location()) {e}
    replay()
    collect({slot("abstract");content-source()},hidden:true)
  }else{
  if mode=="main"{collect({run(slots.body);slot("figures");slot("tables")})}else{run(slots.body);slot("figures");slot("tables")}
  if has(slot("ethics-considerations")){section([Ethical Considerations],slot("ethics-considerations"))}
  let data=slot(if b{"data-availability-blind"}else{"data-availability"})
  if has(data){section([Data Availability],data)}
  let ai=slot("ai-use")
  let ack=slot("acknowledgements")
  if mode=="complete" and not b and has(ack){section([Acknowledgments],ack)}
  if mode=="main" and not b and has(ack){block(above:6pt)[Acknowledgments are not included in the Art Papers review manuscript; they appear in the complete reading copy.]}
  if has(ai){section([AI Disclosure],ai)}
  if has(slot("bib_manual")) or has(slots.bibliography){
    heading(numbering:none)[References]
    if has(slots.bibliography){render-bib(slots.bibliography,size:8pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:14pt)}
    else if has(slot("bib_manual")){slot("bib_manual")}
  }
  if has(slot("appendix")){
    set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0)
    if mode=="main"{collect(slots.appendix)}else{slots.appendix}
  }
  }
}
