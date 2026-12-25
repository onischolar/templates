#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let sv=meta.at("lang_code",default:"sv")=="sv"
  let tr(a,b)=if sv {a} else {b}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let series= [Gothenburg Studies in Educational Sciences #val("series_no")]
  let title=meta.title
  let main-size=tr(11pt,10.3pt)
  let base=13.7pt
  let lead=base - main-size
  let numbering-mode=val("chapter_numbering")
  let numbered=numbering-mode=="numbered" or (numbering-mode!="none" and not sv)
  let short-title=if val("short_title")!="" {val("short_title")} else {tr([Avhandling],[Dissertation])}
  let work=("abstract","summary-other","dedication","acknowledgements","abbreviations","studies","body","contributions","bibliography","appendix","publication-notes").any(has)
  show:oni-academic-defaults
  show:oni-figures.with(layout:parts=>{
    if parts.above {
      parts.words
      parts.captions
      v(4pt)
      parts.body
    } else {
      parts.body
      parts.captions
    }
    if parts.note!=none {block(above:0.35em,align(left,text(size:0.85em,parts.note)))}
    parts.footnotes
  })
  set document(title:if title in (none,[],"") {tr([Avhandling],[Dissertation])} else {title},author:authors)
  set text(font:("Garamond",)+latin-serif,size:main-size,lang:tr("sv","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:13.7pt)
  set page(width:160mm,height:230mm,margin:(left:23mm,right:23mm,top:25mm,bottom:18mm),numbering:none)
  show link:set text(fill:black)
  let abstract-page(separate:false)={
    set text(lang:if separate and not sv {"sv"} else {"en"})
    set par(first-line-indent:0pt)
    block(text(size:tr(16.7pt,13.7pt),if separate and not sv {[Sammanfattning]} else {[Abstract]}),below:5pt)
    let swedish-abstract=separate and not sv
    let display-title=if sv and val("title_en")!="" {val("title_en")} else if swedish-abstract and val("title_sv")!="" {val("title_sv")} else {title}
    let keys=if swedish-abstract and val("keywords_sv")!="" {val("keywords_sv")} else if sv and meta.keywords_en_list.len()>0 {meta.keywords_en_list.join(", ")} else {meta.keywords_list.join(", ")}
    let info=((if swedish-abstract {"Titel:"} else {"Title:"},display-title),(if swedish-abstract {"Författare:"} else {"Author:"},authors.join(", ")),(if swedish-abstract {"Språk:"} else {"Language:"},if swedish-abstract {"Engelska"} else {tr("Swedish","English")}),("ISSN:","0436-1121"),("ISSN:",val("issn")),("ISBN:",if named and val("isbn_print")!="" {[#val("isbn_print") (print)]} else {none}),("ISBN:",if named and val("isbn_pdf")!="" {[#val("isbn_pdf") (pdf)]} else {none}),(if swedish-abstract {"Nyckelord:"} else {"Keywords:"},keys))
    grid(columns:(55pt,1fr),align:left+top,row-gutter:lead,column-gutter:1pt,..info.filter(x=>x.at(1) not in (none,"",[],[ ])).map(x=>(x.at(0),x.at(1))).flatten())
    v(base)
    let abs=if separate and not sv and has("summary-other") {s("summary-other")} else {s("abstract")}
    if abs!=none {set par(first-line-indent:13.7pt);abs}
    if separate and named and val("defence")!="" {v(base);block([Disputation: #val("defence")])}
  }
  if val("output")=="abstract" {
    abstract-page(separate:true)
  } else {
    if work {
      {
        set par(justify:false,first-line-indent:0pt)
        v(90pt)
        align(center,text(size:16.7pt,title))
      }
      pagebreak(weak:true)
      {
        set par(justify:false,first-line-indent:0pt)
        block([Acta Universitatis Gothoburgensis])
        block(series)
        if val("editors")!="" {v(10pt);block(text(size:9pt,[#tr([Redaktörer:],[Editors:]) #val("editors")]))}
      }
      pagebreak(weak:true)
    }
    {
      set par(justify:false,first-line-indent:0pt)
      align(center,{
        text(size:8.4pt,[ACTA UNIVERSITATIS GOTHOBURGENSIS])
        if val("series_no")!="" {linebreak();text(size:8.4pt,upper(series))}
      })
      v(92pt)
      pad(left:13.5pt,{
        block(text(size:21.2pt,title))
        if val("subtitle")!="" {block(text(size:13.7pt,val("subtitle")))}
        v(24pt)
        if authors.len()>0 {block(text(size:13.7pt,authors.join(", ")))}
      })
      v(1fr)
      align(right,text(size:9pt,upper(tr([Göteborgs universitet],[University of Gothenburg]))))
    }
    if work {
      pagebreak(weak:true)
      if named {
        set text(size:9.8pt)
        set par(justify:false,first-line-indent:0pt,leading:3.9pt,spacing:3.9pt)
        v(1fr)
        if authors.len()>0 {block([© #upper(authors.join(", ")) #val("year")])}
        if val("issn")!="" {block([ISSN #val("issn")])}
        block([ISSN 0436-1121])
        if val("isbn_print")!="" {block([ISBN #val("isbn_print") (#tr([tryckt],[printed]))])}
        if val("isbn_pdf")!="" {block([ISBN #val("isbn_pdf") (pdf)])}
        v(13.7pt)
        if val("department")!="" {block([#tr([Akademisk avhandling vid],[Doctoral dissertation at]) #val("department").])}
        block(tr([Göteborgs universitet],[University of Gothenburg]))
        if val("repository")!="" {v(13.7pt);block([#tr([Publikationen finns även i fulltext på:],[The publication is also available in full text at:])\ #link(val("repository"))])}
        if has("publication-notes") {v(13.7pt);s("publication-notes")}
        if val("printing")!="" {v(13.7pt);block([#tr([Tryck:],[Print:]) #val("printing")])}
        pagebreak(weak:true)
      }
      if has("abstract") {abstract-page();pagebreak(weak:true)}
      if named and has("dedication") {s("dedication");pagebreak(weak:true)}
      set heading(numbering:if numbered { (..n)=> {let a=n.pos();if a.len()==1 {[#tr([Kapitel],[Chapter]) #a.first()]} else {numbering("1.1",..a)}} } else {none},supplement:tr([Kapitel],[Chapter]))
      show heading.where(level:1):set heading(supplement:[])
      show heading:set text(weight:"regular")
      show heading:set par(justify:false,first-line-indent:0pt)
      show heading:set block(above:8pt,below:8.5pt)
      show heading.where(level:1):set text(size:tr(19pt,19.8pt))
      show heading.where(level:2):set text(size:tr(16.7pt,15.2pt))
      show heading.where(level:3):set text(size:main-size,weight:"bold")
      show heading.where(level:1):set block(above:0pt,below:23pt)
      let front(k,label)=if has(k) {heading(level:1,numbering:none,label);s(k);pagebreak(weak:true)}
      if sv and named {front("acknowledgements",[Tackord])}
      context if has("body") and query(heading.where(outlined:true)).len()>0 {
        heading(level:1,numbering:none,outlined:false,tr([Innehåll],[Contents]))
        show outline.entry:set text(size:9.8pt)
        outline(title:none,depth:3,indent:13.7pt)
        pagebreak(weak:true)
      }
      context if has("body") and (query(figure.where(kind:image)).len()>0 or query(figure.where(kind:table)).len()>0) {
        heading(level:1,numbering:none,outlined:false,tr([Tabell- och figurförteckning],[List of Tables and Figures]))
        show outline.entry:set text(size:9.8pt)
        outline(target:figure.where(kind:table),title:none)
        v(base)
        outline(target:figure.where(kind:image),title:none)
        pagebreak(weak:true)
      }
      if not sv and named {front("acknowledgements",[Acknowledgements])}
      front("abbreviations",tr([Förkortningar],[Abbreviations]))
      front("studies",if val("form")=="compilation" {tr([Delstudier],[Studies])} else {tr([Publikationer],[Publications])})
      set page(header:context {
        let p=here().page()
        let headings=query(heading.where(level:1)).filter(h=>h.location().page()<=p)
        if headings.len()>0 and headings.last().location().page()!=p {
          let ct=headings.last().body
          set text(size:8.4pt)
          set par(justify:false,first-line-indent:0pt)
          if calc.odd(p) {align(right,[#upper(ct) · #counter(page).display("1")])} else {align(left,[#counter(page).display("1") · #upper(short-title)])}
        } else if headings.len()==0 {align(if calc.odd(p) {right} else {left},counter(page).display("1"))}
      })
      show heading.where(level:1):h=>{pagebreak(weak:true);h}
      set figure(numbering:"1",gap:9pt)
      set figure.caption(separator:[. ])
      show figure:set block(above:lead,below:lead)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set text(font:("Arial",)+latin-sans,size:8.4pt)
      show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
      show figure.caption:set block(width:100%,sticky:true)
      show figure.caption:set align(left)
      set table(inset:2pt,align:left+top)
      show table.cell:set text(font:("Arial",)+latin-sans,size:8pt)
      show footnote.entry:set text(size:9pt)
      show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
      set math.equation(numbering:"(1)",number-align:right)
      if has("body") {s("body")}
      if named and has("contributions") {heading(level:1,numbering:none,tr([Egna bidrag],[Author Contributions]));s("contributions")}
      if has("summary-other") {
        heading(level:1,numbering:none,tr([Summary],[Svensk sammanfattning]))
        {set text(lang:tr("en","sv"));s("summary-other")}
        pagebreak(weak:true)
      }
      if has("bibliography") {
        heading(level:1,numbering:none,tr([Litteraturlista],[Bibliography]))
        render-bib(s("bibliography"),size:9.8pt,leading:3.9pt,entry-spacing:3.9pt,hanging-indent:13.7pt)
      }
      if has("appendix") {
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:tr([Bilaga],[Appendix]))
        show heading.where(level:1):set heading(supplement:tr([Bilaga],[Appendix]))
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
        set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
        show heading.where(level:1):h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        s("appendix")
      }
    }
  }
}
