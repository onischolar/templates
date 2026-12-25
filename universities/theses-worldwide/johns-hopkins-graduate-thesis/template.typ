#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let get(k,default:"") = {
    let x=meta.at(k,default:default)
    if x in (none,"") {default}else{x}
  }
  let src(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let present(k)=has(src(k))
  let authors=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=authors.join(", ")
  let advisor=if meta.is_blind {""}else{get("primary_reader")}
  let readers=if meta.is_blind{()}else{get("secondary_readers").split("\n").map(str.trim).filter(has)}
  let phd=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree",default:if phd {"Doctor of Philosophy"}else{"Master of Science"})
  let font=if get("font_style")=="serif"{latin-serif}else{latin-sans}
  let binding=if get("print_format")=="print" {1.5in}else{1in}
  let margins=(left:binding,right:1in,top:1in,bottom:1in)
  let pagem=(left:binding,right:1in,top:1in,bottom:1.35in)
  let db=15.6pt
  let line-height=27.6pt
  let compact(c)={
    set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
    c
  }
  let leaf()=pagebreak(weak:true)
  let hasbib=present("bibliography") or slots.at("bib_entries",default:()).len()>0
  let substantial=("abstract","acknowledgements","dedication","epigraph","preface","introduction","body","plates","appendix","biography").any(present) or hasbib
  set document(title:meta.title,author:authors,keywords:meta.at("keywords",default:()))
  set text(font:font,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:db,spacing:db,first-line-indent:(amount:24pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none,{
    align(center,{
      set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
      v(36pt)
      strong(upper(meta.title))
      v(72pt)
      [by]
      if has(author){
        linebreak()
        author
      }
      v(93pt)
      {
        set par(leading:db,spacing:db,first-line-indent:0pt,justify:false)
        [A #if phd{[dissertation]}else{[thesis]} submitted to Johns Hopkins University in conformity with the requirements for the degree of #degree]
      }
      v(36pt)
      [Baltimore, Maryland]
      if has(get("submission_date")){
        linebreak()
        get("submission_date")
      }
      if has(get("copyright_year")) and has(author){
        v(1fr)
        [© #get("copyright_year") #author]
        linebreak()
        [All Rights Reserved]
        v(22pt)
      }
    })
  })
  let chapter-number(n)=numbering("1",n)
  let heading-title(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
  show heading: it=>block(width:100%,above:db,below:db,sticky:true,{
    set text(size:12pt,weight:"bold")
    set par(leading:db,spacing:db,first-line-indent:0pt,justify:false)
    if it.level==1{
      set text(size:18pt)
      align(left,{
        if it.numbering!=none{
          context {
            if it.supplement==[Appendix] {
              [Appendix #numbering("A",counter(heading).get().first())]
            }else{
              [Chapter #chapter-number(counter(heading).get().first())]
            }
          }
          linebreak()
        }
        it.body
      })
    }else{align(left,it)}
  })
  let front(k,t)=if present(k){
    heading-title(t)
    src(k)
    leaf()
  }
  let items(t,sel)=context if query(sel).len()>0{
    heading-title(t)
    compact(outline(title:none,target:sel))
    leaf()
  }
  if substantial{
    set page(margin:pagem,numbering:"i",footer:auto,number-align:bottom+center,footer-descent:4pt)
    counter(page).update(2)
    if present("abstract") or has(advisor) or readers.len()>0{
      heading-title([Abstract])
      if present("abstract"){src("abstract")}
      if has(advisor){
        block(width:100%,above:line-height,sticky:readers.len()>0,{
          set par(first-line-indent:0pt,justify:false)
          [#strong[Primary Reader and Advisor:] #advisor]
        })
      }
      for n in readers{
        block(width:100%,{
          set par(first-line-indent:0pt,justify:false)
          [#strong[Reader:] #n]
        })
      }
      leaf()
    }
    front("acknowledgements",[Acknowledgments])
    front("dedication",[Dedication])
    front("epigraph",[Epigraph])
    front("preface",[Preface])
    heading-title([Contents],listed:false)
    {
      set par(first-line-indent:0pt,leading:db,spacing:db,justify:false)
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,target:heading.where(outlined:true),depth:5,indent:18pt)
    }
    leaf()
    items([List of Tables],figure.where(kind:table,outlined:true))
    items([List of Figures],figure.where(kind:image,outlined:true,supplement:[Figure]))
    items([List of Plates],figure.where(kind:image,outlined:true,supplement:[Plate]))
    if present("introduction") or present("body") or present("appendix") or present("plates") or hasbib or present("biography"){
      set page(numbering:"1",footer:auto,number-align:bottom+center,footer-descent:4pt)
      counter(page).update(1)
      let seq(c)=if c.has("children"){c.children}else{(c,)}
      let first-level(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
      let chapters(c)={
        for x in seq(c){
          if first-level(x){
            leaf()
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
          }
          x
        }
      }
      show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      show footnote.entry:it=>compact(text(size:10pt,it))
      set figure(gap:7pt)
      show figure:set block(above:line-height,below:line-height)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure(supplement:[Figure])
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},compact(it)))
      set table(align:left+top)
      show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      if present("introduction"){
        counter(heading).update(0)
        set heading(numbering:"1.1",supplement:[Chapter])
        show figure:set figure(numbering:n=>[#counter(heading).get().first().#n])
        set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
        if not seq(src("introduction")).any(first-level){heading(level:1,[Introduction])}
        src("introduction")
        leaf()
      }
      if present("body"){
        if not present("introduction"){counter(heading).update(0)}
        set heading(numbering:"1.1",supplement:[Chapter])
        show figure:set figure(numbering:n=>[#counter(heading).get().first().#n])
        set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
        chapters(src("body"))
      }
      if present("plates"){
        leaf()
        heading-title([Plates])
        show figure.where(kind:image):set figure(supplement:[Plate])
        counter(figure.where(kind:image)).update(0)
        show figure:set figure(numbering:"1")
        src("plates")
      }
      if present("appendix"){
        leaf()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:[Appendix])
        show figure:set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
        set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
        chapters(src("appendix"))
      }
      if hasbib{
        leaf()
        heading-title([Bibliography])
        render-bib(src("bibliography"),size:12pt,leading:1.8pt,entry-spacing:db,hanging-indent:36pt)
      }
      if present("biography"){
        leaf()
        heading-title([Vita])
        src("biography")
      }
    }
  }
}
