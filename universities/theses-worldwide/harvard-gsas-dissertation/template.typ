#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left,continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:5pt),align(left,[Table #counter(figure.where(kind:table)).display() (Continued)]))
  })
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if x in (none,""){default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let present(k)=has(src(k))
  let names=if meta.is_blind {()}else{meta.authors.map(a=>a.name)}
  let author=names.join(", ")
  let advisors=if meta.is_blind{()}else{(get("advisor"),get("advisor2")).filter(has)}
  let font=get("font_style",default:"serif")
  let face=if font=="sans" {latin-sans}else{latin-serif}
  let size=if font=="sans" {10pt}else{12pt}
  let leading=1.3*size
  let baseline=size+leading
  let year=get("copyright_year")
  let lic=get("copyright_license",default:"reserved")
  let license=if lic=="reserved" {[All rights reserved.]}else{[Creative Commons #upper(lic.replace("cc-","CC ")) 4.0]}
  let margins=(left:1in,right:1in,top:1in,bottom:1in)
  let pagem=(left:1in,right:1in,top:1in,bottom:1.35in)
  let hasbib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let significant=("abstract","acknowledgements","dedication","preface","epigraph","glossary","introduction","body","appendix","supplementary","index").any(present) or hasbib
  let leaf()=pagebreak(weak:true)
  let compact(c)={
    set par(leading:0.15*size,spacing:0.15*size,first-line-indent:0pt,justify:false)
    c
  }
  let heading-title(t,outlined:true)=heading(level:1,numbering:none,outlined:outlined,t)
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:face,size:size,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  if present("acceptance-certificate") and not meta.is_blind and get("include_certificate",default:true){
    page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
      show figure:set figure(numbering:none,outlined:false)
      show figure.caption:it=>[]
      align(center,src("acceptance-certificate"))
    })
  }
  page(paper:"us-letter",margin:margins,numbering:"i",header:none,footer:none,{
    counter(page).update(1)
    show heading: it=>[]
    heading-title([Title Page])
    align(center,{
      set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
      emph(meta.title)
      v(2*baseline)
      [A dissertation presented]
      linebreak()
      [by]
      if has(author){
        linebreak()
        author
      }
      if has(get("department")){
        linebreak()
        [to]
        linebreak()
        get("department")
      }
      linebreak()
      [in partial fulfillment of the requirements]
      linebreak()
      [for the degree of]
      linebreak()
      [Doctor of Philosophy]
      if has(get("subject")){
        linebreak()
        [in the subject of]
        linebreak()
        get("subject")
      }
      v(4*baseline)
      [Harvard University]
      linebreak()
      [Cambridge, Massachusetts]
      if has(get("date")){
        linebreak()
        get("date")
      }
    })
  })
  if significant or has(author) or has(year){
    page(paper:"us-letter",margin:margins,numbering:"i",header:none,footer:none,{
      counter(page).update(2)
      show heading: it=>[]
      heading-title([Copyright])
      v(1fr)
      align(center,{
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        [© #year #author]
        linebreak()
        license
      })
      v(1fr)
    })
  }
  show heading: it=>block(width:100%,above:leading,below:leading,sticky:true,{
    set text(size:size,weight:"bold")
    set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
    align(if it.level==1{center}else{left},it)
  })
  let page-section(k,t)=if present(k){
    heading-title(t)
    src(k)
    leaf()
  }
  let list-page(t,sel)=context if query(sel).len()>0{
    heading-title(t)
    compact(outline(title:none,target:sel))
    leaf()
  }
  if significant{
    set page(margin:pagem,numbering:"i",footer:auto,number-align:bottom+center,footer-descent:4pt)
    counter(page).update(3)
    if present("abstract"){
      grid(columns:(1.15fr,1fr),gutter:18pt,align:(left+top,right+top),{
        set par(first-line-indent:0pt,justify:false)
        if advisors.len()>0{[Dissertation Advisor: #advisors.join(", ")]}
      },{
        set par(first-line-indent:0pt,justify:false)
        author
      })
      v(baseline)
      align(center,block(width:100%,{
        set par(first-line-indent:0pt,justify:false)
        meta.title
      }))
      v(baseline)
      heading-title([Abstract])
      src("abstract")
      leaf()
    }
    heading-title([Table of Contents])
    compact(outline(title:none,target:heading.where(outlined:true),depth:5,indent:18pt))
    leaf()
    list-page([List of Tables],figure.where(kind:table,outlined:true))
    list-page([List of Figures],figure.where(kind:image,outlined:true))
    page-section("acknowledgements",[Acknowledgments])
    page-section("dedication",[Dedication])
    page-section("preface",[Preface])
    page-section("epigraph",[Epigraph])
    page-section("glossary",[Glossary])
    if present("introduction") or present("body") or present("appendix") or hasbib or present("supplementary") or present("index"){
      set page(numbering:"1",footer:auto,number-align:bottom+center,footer-descent:4pt)
      counter(page).update(1)
      let seq(c)=if c.has("children"){c.children}else{(c,)}
      let chapter(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
      let chapters(c)={
        for x in seq(c){
          if chapter(x){leaf()}
          x
        }
      }
      set figure(gap:7pt)
      show figure:set block(above:baseline,below:baseline)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.where(kind:image):set figure(supplement:[Figure])
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},compact(it)))
      set table(align:left+top)
      show table.cell:set par(leading:0.15*size,spacing:0.15*size,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:0.15*size,spacing:0.15*size,first-line-indent:0pt)
      show footnote.entry: it=>compact(text(size:size,it))
      if present("introduction"){
        set heading(numbering:none)
        if not seq(src("introduction")).any(chapter){heading-title([Introduction])}
        src("introduction")
        leaf()
      }
      if present("body"){
        counter(heading).update(0)
        set heading(numbering:"1.1",supplement:[Chapter])
        chapters(src("body"))
      }
      if present("appendix"){
        leaf()
        counter(heading).update(0)
        set heading(numbering:(..n)=>{
          let ns=n.pos()
          if ns.len()==1{[Appendix #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
        },supplement:[Appendix])
        chapters(src("appendix"))
      }
      if hasbib{
        leaf()
        heading-title([Bibliography])
        render-bib(src("bibliography"),size:size,leading:0.15*size,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("supplementary"){
        leaf()
        heading-title([Supplementary Materials])
        src("supplementary")
      }
      if present("index"){
        leaf()
        heading-title([Index])
        src("index")
      }
    }
  }
}
