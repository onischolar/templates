#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let narrow=("Arial Narrow",)+latin-sans
  let short=if has(g("short_title")){g("short_title")}else{
    let w=meta.title.split(" ")
    let n=w.len()
    let title=w.join(" ")
    while title.len()>65 and n > 1{n -= 1;title=w.slice(0,n).join(" ")}
    title
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",columns:2,margin:(left:20mm,right:14.4mm,top:20mm,bottom:18mm),
    header:context{
      if counter(page).get().first()>1{
        set text(font:narrow,size:8pt)
        align(center,[#if authors.len()>0{authors.first().name;if authors.len()>1{[ et al.]};[: ]}#short])
      }
    },
    footer:context{
      set text(font:narrow,size:8pt)
      grid(columns:(1fr,auto),[TEHNIČKI GLASNIK],counter(page).display())
    })
  set columns(gutter:10mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code,hyphenate:false)
  set par(justify:true,leading:1.5pt,spacing:1.5pt,first-line-indent:(amount:6mm,all:true))
  let hnum(..ns)=if ns.pos().len()==1{numbering("1.",..ns.pos())}else{numbering("1.1",..ns.pos())}
  set heading(numbering:hnum)
  show heading:set text(font:narrow,size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:10pt,below:10pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:[ ])
  show figure.caption:set text(font:narrow,size:8pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.2pt)
  show figure.caption:set block(width:100%,sticky:true,above:4pt,below:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:center+horizon,stroke:.5pt)
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.2pt)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  let app-num(n)=[#numbering("A",counter(heading).get().first()).#n]
  let eq-app(n)=[(#app-num(n))]
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==figure and e.kind in (image,table){
      let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
      let k=if e.kind==image{[Fig.]}else{[Tab.]}
      let a=if e.numbering==app-num{[#numbering("A",counter(heading).at(e.location()).first()).#n]}else{numbering(e.numbering,n)}
      link(it.target,[#k #a])
    }else if e!=none and e.func()==math.equation{
      let n=counter(math.equation).at(e.location()).first()
      let a=if e.numbering==eq-app{[#numbering("A",counter(heading).at(e.location()).first()).#n]}else{n}
      link(it.target,[Eq. (#a)])
    }else{it}
  }
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.35pt)
  let field(label,b)=if has(b){heading(level:1,numbering:none,label);b}
  let titleblock()={
    set text(font:narrow,size:8pt)
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    grid(columns:(1fr,1fr),[ISSN 1846-6168 (Print), ISSN 1848-5588 (Online)],align(right,g("article_type")))
    if has(g("received")) or has(g("accepted")){
      align(right,[
        #if has(g("received")){[Received: #g("received")]}
        #if has(g("accepted")){[ Accepted: #g("accepted")]}
      ])
    }
    v(28pt)
    align(center,text(size:14pt,weight:"bold",meta.title))
    if authors.len()>0{
      v(14pt)
      align(center,text(size:10pt,authors.map(a=>a.name).join(", ")))
    }
    if has(s("abstract")){
      v(14pt)
      block(width:100%,{
        set par(justify:true,first-line-indent:0pt,leading:1.2pt)
        [*Abstract:* #s("abstract")]
      })
    }
    if meta.keywords_list.len()>0{
      v(8pt)
      [*Keywords:* #meta.keywords_list.sorted().join("; ")]
    }
    v(20pt)
  }
  place(top,scope:"parent",float:true,titleblock())
  if has(s("introduction")){heading([Introduction]);s("introduction")}
  s("body")
  if has(s("conclusion")){heading([Conclusions]);s("conclusion")}
  s("figures")
  s("tables")
  s("figure-legends")
  if not meta.is_blind{
    field([Acknowledgements],s("acknowledgements"))
    field([Funding],s("funding"))
    field([Author note],s("author-note"))
  }
  field([Conflict of interest],s("competing-interests"))
  field([Data availability],s("data-availability"))
  field([Ethics],s("ethics-statement"))
  field([Declaration of AI use],s("ai-declaration"))
  if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading([References])
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    let manual=slots.at("bib_manual",default:none)
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:1.35pt)}else if has(manual){manual}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,above:10pt,below:10pt,align(center,upper([
      #h.supplement #context numbering(h.numbering,..counter(heading).at(h.location())): #h.body
    ])))
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:eq-app)
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  if authors.len()>0{
    v(10pt)
    text(font:narrow,size:8pt,weight:"bold",[Authors’ contacts:])
    for a in authors{
      block(above:8pt,{
        set text(font:narrow,size:8pt)
        set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
        a.name
        let af=a.at("affiliation",default:"")
        let em=a.at("email",default:"")
        if has(af){linebreak();af}
        if has(em){linebreak();em}
      })
    }
  }
}
