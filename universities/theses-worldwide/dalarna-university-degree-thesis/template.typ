#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""}else{str(x)}
  }
  let sv=val("language")=="sv"
  let tr(a,b,l:sv)=if l {a}else{b}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(n=>n not in (none,""))}else{()}
  let title=meta.at("title",default:"")
  let cycle=if val("degree")=="master" {tr([Avancerad nivå],[Second Cycle])}else{tr([Grundnivå],[First Cycle])}
  let typ=tr([Examensarbete],[Degree Thesis])
  let school=tr([Högskolan Dalarna],[Dalarna University])
  let work=("abstract","abstract-en","abstract-sv","body","bibliography","appendix").any(has)
  let main=("body","bibliography","appendix").any(has)
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {typ}else{title},author:names)
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:30mm,bottom:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:if sv {"sv"}else{"en"},top-edge:1em,bottom-edge:0pt)
  // 1.25 line spacing; paragraph spacing is one leading, not zero line separation.
  set par(justify:false,leading:5.25pt,spacing:5.25pt,first-line-indent:0pt)
  let sans=( "Arial",)+latin-sans
  let htitle=if val("running_title")!="" {val("running_title")}else{
    let short=""
    for word in val("title").split(" ") {
      if (short+" "+word).len()>120 and short!="" {break}
      short=if short=="" {word}else{short+" "+word}
    }
    short
  }
  let hdr={
    set par(justify:false,leading:2pt,spacing:2pt)
    align(right,text(size:12pt,hyphenate:false,htitle))
  }
  block(width:100%,height:100%,{
    set text(font:sans)
    set par(justify:false,leading:2pt,spacing:0pt)
    grid(columns:(1fr,1fr),align:(left, right),
      text(size:14pt,fill:rgb("#5b2b7d"),school),
      text(size:20pt,weight:"bold",typ))
    let details=block(width:100%,{
      text(size:28pt,weight:"bold",title)
      if val("subtitle")!="" {v(5pt);text(size:18pt,val("subtitle"))}
      let atitle=val(if sv {"title_en"}else{"title_sv"})
      let ast=val(if sv {"subtitle_en"}else{"subtitle_sv"})
      if atitle!="" {
        v(12pt)
        text(size:16pt,weight:"bold",atitle)
        if ast!="" {v(3pt);text(size:12pt,ast)}
      }
      v(16pt)
      set text(size:12pt)
      let entry(k,v)=if v not in (none,"",[],[ ]) {block(width:100%,above:0pt,below:2.5pt,[#strong(k) #v])}
      entry(tr([Författare:],[Author:]),names.join(linebreak()))
      entry(tr([Nivå:],[Cycle:]),cycle)
      entry(tr([Kursnamn:],[Course name:]),val("course"))
      entry(tr([Kurskod:],[Course code:]),val("course_code"))
      entry(tr([Högskolepoäng:],[Credits:]),val("credits"))
      if named {entry(tr([Handledare:],[Supervisor:]),val("supervisor"))}
      entry(tr([Institution:],[School:]),val("school"))
      if named {entry(tr([Examinator:],[Examiner:]),val("examiner"))}
      entry(tr([Examinationsdatum:],[Date of examination:]),val("term"))
    })
    context {
      let h=measure(details,width:160mm).height
      v(calc.max(12pt,calc.min(if sv {82mm}else{75mm},242mm - 20pt - h - 10mm)))
      details
    }
  })
  if work {
    pagebreak(weak:true)
    set page(header:hdr,header-ascent:50%,numbering:none)
    // Consent is a separate school form; no selection is made on the user's behalf.
    if named {
      v(if sv {79mm}else{61mm})
      set par(leading:5.25pt,spacing:12pt)
      tr([Examensarbetet kan publiceras som öppen fulltext i DiVA, vilket gör det tillgängligt för läsning och nedladdning. Högskolan Dalarna rekommenderar öppen publicering.],[Dalarna University offers full-text publication of theses in DiVA. Open access makes work freely available and increases its visibility; the university recommends open access publication.])
      parbreak()
      tr([Jag/vi medger publicering i fulltext (Open Access):],[I/we consent to open access publication in full text:])
      parbreak()
      let selected=val("permission")
      let box-check(on)=box(width:12pt,height:12pt,baseline:1pt,stroke:.7pt,align(center+ horizon,if on {text(size:11pt,[×])}else{[]}))
      grid(columns:(50%,50%),align:left,
        [#tr([Ja],[Yes]) #box-check(selected=="yes")],
        [#tr([Nej],[No]) #box-check(selected=="no")])
      pagebreak(weak:true)
    }
    set heading(numbering:"1.1.",supplement:tr([Avsnitt],[Section]))
    show heading:set text(font:sans,size:12pt,weight:"bold")
    show heading.where(level:1):set text(size:16pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:3):set text(size:13pt)
    show heading:set block(width:100%,above:12pt,below:7pt,sticky:true)
    show heading.where(level:1):set block(above:22pt,below:12pt)
    show heading:set par(justify:false,leading:4pt,first-line-indent:0pt)
    let sub(c)=block(width:100%,above:16pt,below:7pt,text(font:sans,size:16pt,weight:"bold",c))
    let abstracts={
      let abs(k,l,primary:false)=if has(k) {
        set text(lang:if l {"sv"}else{"en"})
        set par(leading:5.25pt,spacing:5.25pt,first-line-indent:0pt)
        sub(tr([Sammanfattning],[Abstract],l:l))
        s(k)
        let keys=if primary {meta.keywords}else{val("keys_"+(if l {"sv"}else{"en"}))}
        if keys not in (none,[],[ ],"") {
          v(6pt)
          if sv {strong(tr([Nyckelord:],[Keywords:],l:l));linebreak()}
          else {sub(tr([Nyckelord],[Keywords],l:l))}
          keys
        }
      }
      if sv {
        abs("abstract-en",false)
        if has("abstract"){abs("abstract",true,primary:true)}else{abs("abstract-sv",true,primary:true)}
      }else{
        if has("abstract"){abs("abstract",false,primary:true)}else{abs("abstract-en",false,primary:true)}
        abs("abstract-sv",true)
      }
    }
    let toc={
      text(size:18pt,tr([Innehållsförteckning],[Table of Contents]))
      v(12pt)
      if not sv and (has("abstract") or has("abstract-en")) {
        block(width:100%,above:0pt,below:3pt,strong([Abstract]))
        if meta.keywords not in (none,[],[ ],""){block(width:100%,above:0pt,below:6pt,strong([Keywords]))}
      }
      show outline.entry:set text(size:12pt,weight:"regular")
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry:set block(above:0pt,below:5.25pt)
      outline(title:none,depth:3,indent:11pt)
      if has("bibliography") {
        context {
          let r=query(<dal-ref-start>).first(default:none)
          if r!=none {
            block(width:100%,above:0pt,below:5.25pt,strong([#link(r.location(),tr([Referenser],[References]))#if sv {box(width:1fr,repeat[.]);str(counter(page).at(r.location()).first())}]))
          }
        }
      }
      if has("appendix") {
        context {
          let r=query(<dal-app-end-start>).first(default:none)
          if r!=none {block(width:100%,above:0pt,below:5.25pt,strong([#link(r.location(),tr([Bilagor],[Appendices]))#if sv {box(width:1fr,repeat[.]);str(counter(page).at(r.location()).first())}]))}
        }
      }
    }
    if sv {
      if (has("abstract") or has("abstract-en") or has("abstract-sv")) {abstracts;pagebreak(weak:true)}
      context if query(heading.where(outlined:true)).len()>0 or has("bibliography") or has("appendix") {toc;pagebreak(weak:true)}
    }else{
      context if query(heading.where(outlined:true)).len()>0 or has("bibliography") or has("appendix") {toc;pagebreak(weak:true)}
      if (has("abstract") or has("abstract-en") or has("abstract-sv")) {
        set page(margin:35mm,header:hdr,numbering:none)
        abstracts
        pagebreak(weak:true)
      }
    }
    if has("body") {
      let foot=context {
        let a=query(<dal-body-start>).first(default:none)
        if a!=none {align(center,str(here().page() - a.location().page() + 1))}
      }
      set page(margin:35mm,header:hdr,header-ascent:55%,footer:foot,footer-descent:25%,numbering:"1")
      counter(page).update(1)
      [#metadata(none) <dal-body-start>]
      set table(align:left+top)
      set figure(numbering:"1",gap:6pt)
      show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
      set figure.caption(separator:[. ],position:bottom)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set block(width:100%,above:0pt,below:0pt,sticky:true)
      show figure.caption:set align(left)
      show figure.caption:set par(justify:false,leading:3pt,spacing:0pt)
      show:oni-figures.with(layout:p=>{
        if p.above {p.words;p.captions;v(6pt);p.body}
        else {p.body;v(4pt);p.captions}
        if p.note!=none {p.note}
        p.footnotes
      })
      set math.equation(numbering:"(1)")
      s("body")
    }
    if has("bibliography") {
      pagebreak(weak:true)
      set page(margin:(left:25mm,right:25mm,top:30mm,bottom:25mm),header:none,footer:none,numbering:"1")
      [#metadata(none) <dal-ref-start>]
      sub(tr([Referenser],[References]))
      render-bib(s("bibliography"),size:12pt,leading:5.25pt,entry-spacing:8pt,hanging-indent:24pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      set page(margin:(left:25mm,right:25mm,top:30mm,bottom:25mm),header:none,footer:none,numbering:"1")
      [#metadata(none) <dal-app-end-start>]
      sub(tr([Bilagor],[Appendices]))
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1 {[#tr([Bilaga],[Appendix]) #(n.first()).]}else{numbering("1.1.",..n)}
      },outlined:false,supplement:tr([Bilaga],[Appendix]))
      set table(align:left+top)
      set figure(outlined:false,numbering:"1",gap:6pt)
      show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
      set figure.caption(position:bottom,separator:[. ])
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set block(width:100%,above:0pt,below:0pt,sticky:true)
      show figure.caption:set align(left)
      show:oni-figures.with(layout:p=>{
        if p.above {p.words;p.captions;v(6pt);p.body}
        else {p.body;v(4pt);p.captions}
        if p.note!=none {p.note}
        p.footnotes
      })
      set math.equation(numbering:"(1)")
      s("appendix")
    }
  }
}
