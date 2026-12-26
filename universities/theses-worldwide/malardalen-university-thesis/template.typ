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
  let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name).filter(n=>n not in (none,""))}
  let title=meta.at("title",default:"")
  let degree=val("degree")
  let kind=if degree=="project" {tr([Examensarbete],[Degree project])}
    else if degree=="master-one" {tr([Magisteruppsats],[Master's thesis])}
    else if degree=="master" {tr([Masteruppsats],[Master's thesis])}
    else {tr([Kandidatuppsats],[Bachelor's thesis])}
  let school=tr([Mälardalens universitet],[Mälardalen University])
  let cover=true
  let sans=("Arial",)+latin-sans
  let garamond=("Georgia",)+latin-serif
  let leading=if val("variant")=="extended" {7.8pt}else{4.7pt}
  let work=("abstract","abstract-en","abstract-sv","acknowledgements","body","bibliography","appendix").any(has)
  show:oni-academic-defaults
  set document(title:if title in (none,"",[]) {kind}else{title},author:names)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:garamond,size:11pt,lang:if sv {"sv"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:leading,spacing:10pt,first-line-indent:0pt)
  block(width:100%,height:100%,{
    set text(font:sans)
    set par(justify:false,leading:4pt,spacing:0pt)
    text(size:18pt,weight:"bold",fill:rgb("#d95500"),school)
    if val("school")!="" {v(7pt);text(font:garamond,size:10pt,val("school"))}
    v(1fr)
    block(width:100%,{
      text(size:28pt,weight:"regular",upper(title))
      if val("subtitle")!="" {v(8pt);text(font:garamond,size:12pt,val("subtitle"))}
      if names.len()>0 {v(12pt);text(size:11pt,weight:"bold",fill:rgb("#e36a14"),names.map(upper).join(linebreak()))}
    })
    v(1fr)
    let entry(k,v)=if v not in (none,"",[]) {
      block(width:100%,above:0pt,below:2pt,[#emph(k) #v])
    }
    set text(font:garamond,size:10pt)
    grid(columns:(1fr,1fr),gutter:12pt,align:left+top,
      {
        entry(tr([Huvudområde:],[Main field:]),val("major"))
        entry(tr([Nivå:],[Level:]),if degree=="master" {tr([Avancerad nivå],[Second cycle])}else{tr([Grundnivå],[First cycle])})
        entry(tr([Högskolepoäng:],[Credits:]),val("credits"))
        entry(tr([Program:],[Programme:]),val("programme"))
        entry(tr([Kursnamn:],[Course:]),val("course"))
        entry(tr([Kurskod:],[Course code:]),val("course_code"))
      },
      {
        if not meta.is_blind {
          entry(tr([Handledare:],[Supervisor:]),val("supervisor"))
          entry(tr([Examinator:],[Examiner:]),val("examiner"))
        }
        entry(tr([Seminariedatum:],[Seminar date:]),val("seminar"))
        entry(tr([Betygsdatum:],[Grade date:]),val("grade_date"))
        entry(tr([Termin:],[Semester:]),val("term"))
      })
  })
  if work {pagebreak(weak:true)}
  if work {
    set heading(numbering:"1.1",supplement:tr([Avsnitt],[Section]))
    show heading:set text(font:sans,size:11pt,weight:"bold")
    show heading.where(level:1):set text(size:15pt)
    show heading.where(level:1):it=>upper(it)
    show heading.where(level:2):set text(size:13pt)
    show heading.where(level:3):set text(size:12pt,style:"italic")
    show heading:set block(above:14pt,below:8pt,width:100%,sticky:true)
    show heading:set par(justify:false,leading:4pt,first-line-indent:0pt)
    let front(k,l,key,keys)=if has(k) {
      if l==[Abstract] and sv and val("title_en")!="" {text(size:11pt,upper(val("title_en")));v(8pt)}
      block(width:100%,above:0pt,below:14pt,text(font:sans,size:15pt,weight:"bold",upper(l)))
      s(k)
      if keys not in (none,"",[],[ ]) {v(8pt);[#strong(key) #keys]}
      pagebreak(weak:true)
    }
    if sv {
      if has("abstract"){front("abstract",[Sammanfattning],[Nyckelord:],meta.keywords)}
      else {front("abstract-sv",[Sammanfattning],[Nyckelord:],val("keys_sv"))}
      front("abstract-en",[Abstract],[Keywords:],val("keys_en"))
    }else{
      front("abstract-sv",[Summary],[Keyword:],val("keys_sv"))
      if has("abstract"){front("abstract",[Abstract],[Keywords:],meta.keywords)}
      else {front("abstract-en",[Abstract],[Keywords:],val("keys_en"))}
    }
    front("acknowledgements",tr([Förord],[Preface]),[],none)
    context if query(heading.where(outlined:true)).len()>0 or has("bibliography") or has("appendix") {
      block(width:100%,above:0pt,below:13pt,text(font:sans,size:15pt,weight:"bold",tr([INNEHÅLL],[CONTENTS])))
      show outline.entry:set text(font:sans,size:10pt,weight:"regular")
      show outline.entry.where(level:1):set text(weight:"bold")
      show outline.entry.where(level:1):it=>upper(it)
      show outline.entry:set block(above:0pt,below:2pt)
      outline(title:none,depth:3,indent:12pt)
      if has("bibliography") {
        let r=query(<mdu-ref>).first(default:none)
        if r!=none {block(width:100%,above:0pt,below:2pt,[#link(r.location(),tr([Referenser],[References]))#box(width:1fr,repeat[.])#counter(page).at(r.location()).first()])}
      }
      if has("appendix") {
        let r=query(<mdu-app>).first(default:none)
        if r!=none {block(width:100%,above:0pt,below:2pt,[#link(r.location(),tr([Bilagor],[Appendices]))#box(width:1fr,repeat[.])#counter(page).at(r.location()).first()])}
      }
      pagebreak(weak:true)
    }
    set page(numbering:"1",number-align:center+bottom,footer-descent:25%)
    counter(page).update(1)
    set figure(numbering:"1",gap:6pt)
    set table(align:left+top)
    show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
    set figure.caption(position:bottom,separator:[. ])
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
    if has("body") {s("body")}
    if has("bibliography") {
      pagebreak(weak:true)
      [#metadata(none) <mdu-ref>]
      block(width:100%,above:0pt,below:10pt,text(font:sans,size:15pt,weight:"bold",tr([REFERENSLISTA],[REFERENCES])))
      render-bib(s("bibliography"),size:11pt,leading:leading,entry-spacing:8pt,hanging-indent:24pt)
    }
    if has("appendix") {
      pagebreak(weak:true)
      [#metadata(none) <mdu-app>]
      block(width:100%,above:0pt,below:10pt,text(font:sans,size:15pt,weight:"bold",tr([BILAGOR],[APPENDICES])))
      counter(heading).update(0)
      set heading(outlined:false,numbering:(..ns)=>{let v=ns.pos();if v.len()==1 {[#tr([Bilaga],[Appendix]) #numbering("A",v.first())]}else{numbering("A.1",..v)}},supplement:tr([Bilaga],[Appendix]))
      s("appendix")
    }
  }
}
