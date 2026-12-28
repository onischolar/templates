#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  let work = ("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","abbreviations","endnotes").any(k => has(at(k)))
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  let title=meta.title
  let work=("body","abstract","dedication","acknowledgements","appendix","bibliography","bib_manual","vita").any(k=>has(at(k)))
  let face=get("font_family")
  let size=if face=="calibri" or face=="arial" or face=="georgia"{11pt}else if face=="lucida"{10pt}else{12pt}
  let fonts=if face=="calibri"{("Calibri",)+latin-sans}else if face=="arial"{("Arial",)+latin-sans}else if face=="georgia"{("Georgia",)+latin-serif}else if face=="lucida"{("Lucida Sans Unicode",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let short=get("running_title")
  let source-title=if has(short){short}else{title}
  let running=source-title.split(" ").fold((text:"",stop:false),(a,b)=>{
    let next=if a.text==""{b}else{a.text+" "+b}
    if a.stop or next.len()>50 {(text:a.text,stop:true)}else{(text:next,stop:false)}
  }).text
  set text(font:fonts,lang:"en",size:size,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(leading:size*1.3,spacing:size*1.3,first-line-indent:(amount:.5in,all:true),justify:false)
  show heading:set text(size:size,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:2*size,below:size,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  let centered(x)=align(center,block(width:100%,x))
  let front(t,b,listed:true,top:0pt)={
    pagebreak(weak:true)
    if top>0pt{v(top)}
    heading(level:1,numbering:none,outlined:listed,t)
    b
  }
  if work {
    if has(get("copyright_year")){
      v(1fr)
      centered({
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        [© Copyright by #name #get("copyright_year")]
        parbreak()
        [All Rights Reserved]
      })
      v(12pt)
      pagebreak(weak:true)
    }
    centered({
      set par(first-line-indent:0pt,leading:size*1.3,spacing:size*1.3)
      [The undersigned, approved by the Doctoral Dissertation Committee, have examined the dissertation entitled]
      v(14pt)
      upper(title)
      if has(name){parbreak();[presented by #name]}
      if has(get("degree")){parbreak();[a candidate for the degree of #get("degree")]}
      parbreak()
      [and hereby certify that in their opinion it is worthy of acceptance.]
      v(8pt)
      let members=(get("advisor"),)+get("committee").split(";").filter(s=>s!="")
      for (i,n) in members.enumerate(){
        if has(n){n;parbreak();if i==0{[Committee Chair]}else{[Committee Member]}}
        v(18pt)
        [SIGNATURE: #box(width:65%,line(length:100%,stroke:.5pt))]
        v(10pt)
      }
    })
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if work {"1"}else{none},footer:none,header:context if work{align(right,counter(page).display("1"))})
  centered({
    set par(first-line-indent:0pt,leading:size*1.3,spacing:size*1.3)
    v(1in)
    upper(title)
    v(1fr)
    line(length:100%,stroke:.5pt)
    [A Dissertation]
    parbreak()
    [Presented to]
    parbreak()
    [The Graduate Faculty of]
    parbreak()
    [The University of Wisconsin -- Whitewater]
    line(length:100%,stroke:.5pt)
    v(16pt)
    [In Partial Fulfillment]
    parbreak()
    [Of the Requirements for the Degree]
    if has(get("degree")){parbreak();get("degree")}
    line(length:100%,stroke:.5pt)
    v(1fr)
    if has(name){[By];parbreak();upper(name)}
    if has(get("advisor")){parbreak();[#get("advisor"), Dissertation Chair]}
    if has(get("date")){parbreak();upper(get("date"))}
    v(1fr)
  })
  if work{
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"i",footer:none,header:context align(center,counter(page).display("i")))
    if has(at("dedication")){front([DEDICATION],at("dedication"),top:1in)}
    if has(at("acknowledgements")){front([ACKNOWLEDGEMENTS],{v(24pt);at("acknowledgements")},top:1.3in)}
    if has(at("abstract")){
      pagebreak(weak:true)
      v(2.4in)
      centered({
        upper(title)
        if has(name){v(30pt);upper(name)}
        if has(get("advisor")){v(30pt);[#get("advisor"), Dissertation Chair]}
      })
      v(22pt)
      heading(level:1,numbering:none,[ABSTRACT])
      v(22pt)
      at("abstract")
    }
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([TABLE OF CONTENTS],{
          set par(first-line-indent:0pt,leading:2pt,spacing:10pt)
          show outline.entry:set block(above:8pt,below:8pt)
          outline(title:none,depth:5,indent:.35in)
        },listed:false,top:1in)
      }
      for (t,k) in (([LIST OF TABLES],table),([LIST OF FIGURES],image)){
        if query(figure.where(kind:k)).len()>0{
          front(t,{set par(first-line-indent:0pt,leading:2pt,spacing:10pt);outline(title:none,target:figure.where(kind:k))},top:1in)
        }
      }
    }
    pagebreak(weak:true)
    counter(page).update(2)
    set page(numbering:"1",footer:none,header:context {
      set text(size:size)
      align(left,[#upper(running) #h(1fr) #counter(page).display("1")])
    })
    set heading(numbering:none,outlined:true)
    set figure(gap:6pt)
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:top)
    show figure.caption:it=>context if it.kind in (table,image){
      block(width:100%,sticky:true,{
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
        align(left,[#strong[#it.supplement#if it.numbering!=none{[ #it.counter.display(it.numbering)]}]#linebreak()#emph(it.body)])
      })
    }else{it}
    set table(align:left+top)
    show table:set par(first-line-indent:0pt,leading:2pt,spacing:4pt)
    show footnote.entry:set text(size:size)
    show footnote.entry:set par(first-line-indent:0pt,leading:size*1.3,spacing:size*1.3)
    oni-run-in-headings(at("body"))
    if has(at("bibliography")) or has(at("bib_manual")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,[References])
      if has(at("bibliography")){render-bib(at("bibliography"),size:size,hanging-indent:.5in,leading:size*1.3,entry-spacing:size*1.3)}else{at("bib_manual")}
    }
    if has(at("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      show heading.where(level:1):set heading(numbering:n=>if query(heading.where(level:1,supplement:[Appendix])).len()==1 {[Appendix]}else{[Appendix #numbering("A",n)]},supplement:[Appendix])
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first())#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first())#n)])
      at("appendix")
    }
    if has(at("vita")){front([VITA],{v(24pt);at("vita")},top:1.5in)}
  }
}
