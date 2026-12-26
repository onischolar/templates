#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "en") == "en" { "abstract_en" } else { none }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  let nonempty(x)=x not in (none,"",[],[ ],())
  let field(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:[])
  let exists(k)=nonempty(slot(k))
  let persons=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=persons.join(", ")
  let phd=field("degree_type",d:"doctoral")=="doctoral"
  let program=field("program")
  let degree=if nonempty(field("degree")){field("degree")}else if phd{"Doctor of Philosophy"}else{"Master of Arts"}
  let bind=field("edition")=="bound"
  let sans=field("typeface")=="arial"
  let body-size=if sans{10pt}else{12pt}
  let face=if sans{("Arial",)+latin-sans}else{latin-serif}
  let body-leading=body-size*1.3
  let main=("introduction","body","conclusion","appendix","bibliography","notes").any(exists)
  let full=main or exists("abstract") or exists("abstract_en") or exists("acknowledgements") or exists("dedication") or exists("copyright")
  let numbered=field("section_numbers")=="numbered"
  let step()=pagebreak(weak:true)
  let seq(c)=c.at("children",default:(c,))
  let top-h(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let location=field("folio",d:"bottom-center")
  let folio()=context counter(page).display("1")
  let heading-space=body-leading+body-size*1.15
  show: oni-academic-defaults.with(continued:(page,last)=>if page>0{
    block(width:100%,inset:(bottom:4pt),align(left,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  set document(title:meta.title,author:persons)
  set page(paper:"us-letter",margin:(left:if bind{1.5in}else{1in},right:1in,top:1in,bottom:1in),numbering:none,header:none,footer:none)
  set text(font:face,size:body-size,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:body-leading,spacing:body-leading,first-line-indent:(amount:36pt,all:true),justify:false)
  {
    set text(font:("Arial",)+latin-sans,size:11pt)
    set par(first-line-indent:0pt,leading:2.25pt,spacing:2.25pt)
    align(center,{
      if full or nonempty(program) or nonempty(field("submission_date")){
        v(31pt)
        if nonempty(meta.title){upper(meta.title);parbreak()}
        v(83pt)
        if nonempty(author){author;parbreak()}
        v(38pt)
        if phd{[A DISSERTATION]}else{[A MASTER’S THESIS]}
        v(23.5pt)
        [PRESENTED TO THE FACULTY]
        v(23.5pt)
        [OF PRINCETON UNIVERSITY]
        v(23.5pt)
        [IN CANDIDACY FOR THE DEGREE]
        v(23.5pt)
        [OF #upper(degree)]
        v(37pt)
        [RECOMMENDED FOR ACCEPTANCE BY]
        v(23.5pt)
        if field("unit_type")=="program"{[THE PROGRAM IN]}else{[THE DEPARTMENT OF]}
        v(23.5pt)
        if nonempty(program){upper(program);parbreak()}
        v(52pt)
        if not meta.is_blind and nonempty(field("advisor")){[Adviser: #field("advisor")];parbreak()}
        v(23.5pt)
        if nonempty(field("submission_date")){field("submission_date")}
      }else{
        v(31pt)
        if nonempty(meta.title){upper(meta.title);parbreak()}
        if nonempty(author){v(25pt);author}
      }
    })
  }
  if full{
    step()
    {
      set par(first-line-indent:0pt,leading:body-leading)
      v(1.35in)
      if not meta.is_blind{
        align(center,{
          if exists("copyright"){
            set figure(numbering:none,outlined:false)
            slot("copyright")
          }
          else if nonempty(author){
            let date=field("copyright_year")
            let yr=if nonempty(date){date}else{field("submission_date").split(" ").last()}
            [© Copyright by #author#if nonempty(yr){[, #yr]}. All rights reserved.]
          }
        })
      }
    }
    step()
    set page(numbering:"1",header:if location=="top-right"{align(right,folio())}else{none},footer:if location=="bottom-right"{align(right,folio())}else if location=="top-right"{none}else{align(center,folio())},header-ascent:5pt,footer-descent:5pt)
    step()
    show heading:set text(size:body-size,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:body-leading)
    show heading:set block(above:heading-space,below:body-leading,sticky:true)
    show heading.where(level:1):set align(center)
    let front(title,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,title)
    front([Abstract])
    if exists("abstract"){slot("abstract")}
    if exists("abstract_en"){
      if exists("abstract"){heading(level:2,numbering:none,outlined:false)[English Abstract]}
      slot("abstract_en")
    }
    step()
    if not meta.is_blind and exists("dedication"){
      front([Dedication])
      slot("dedication")
      step()
    }
    if not meta.is_blind and exists("acknowledgements"){
      front([Acknowledgments])
      slot("acknowledgements")
      step()
    }
    let list-page(title,selector,depth:none,listed:true)={
      front(title,listed:listed)
      set par(first-line-indent:0pt,leading:body-leading,spacing:body-leading)
      show outline.entry:it=>block(width:100%,above:if it.element.func()==heading and it.level==1{heading-space}else{body-leading},below:body-leading,it)
      outline(title:none,target:selector,depth:depth,indent:18pt)
      step()
    }
    if main{list-page([Table of Contents],heading.where(outlined:true),depth:5,listed:false)}
    context if query(figure.where(kind:table,outlined:true)).len()>0{list-page([List of Tables],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{list-page([List of Figures],figure.where(kind:image,outlined:true))}
    if main{
      counter(heading).update(0)
      set heading(numbering:if numbered{"1.1"}else{none},supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading.where(level:3):set text(style:"italic")
      show heading.where(level:4):set text(style:"italic")
      show heading.where(level:5):set text(weight:"regular",style:"italic")
      set figure(numbering:"1")
      set math.equation(numbering:"(1)",number-align:right)
      set table(align:left+top)
      show table.cell:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:body-leading,below:body-leading)
      show: oni-figures.with(layout:p=>{
        set par(first-line-indent:0pt,leading:body-size*.15,spacing:body-size*.15)
        if p.above{
          p.words
          block(width:100%,sticky:true,above:0pt,below:0pt,align(left,p.captions))
          v(4pt)
          p.body
        }else{
          p.body
          v(4pt)
          block(width:100%,above:0pt,below:0pt,align(left,p.captions))
        }
        if p.note!=none{block(width:100%,above:4pt,p.note)}
        p.footnotes
      })
      set footnote.entry(indent:0pt,gap:5pt,clearance:12pt)
      show footnote.entry:set text(size:body-size - 1pt)
      show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:body-size*.15,spacing:body-leading,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:.5in,right:.5in),above:body-leading,below:body-leading)
      let started=state("princeton-main",false)
      let chapter()=context{
        if started.get(){step()}
        started.update(true)
      }
      let content(c)=for x in seq(c){
        if top-h(x){chapter()}
        x
      }
      for (k,title) in (("introduction",[Introduction]),("body",[Body]),("conclusion",[Conclusion])){
        if exists(k){
          if k!="body" and not seq(slot(k)).any(top-h){chapter();heading(level:1,title)}
          content(slot(k))
        }
      }
      if exists("appendix"){
        step()
        counter(heading).update(0)
        started.update(false)
        let count=seq(slot("appendix")).filter(top-h).len()
        set heading(numbering:if numbered and count>1{"A.1"}else{none})
        show heading.where(level:1):set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:body-leading,sticky:true,align(center,{
          [Appendix#if count>1{[ #context numbering(it.numbering,..counter(heading).at(it.location()))]}]
          parbreak()
          it.body
        }))
        if count==0{heading(level:1)[Supplementary material]}
        content(slot("appendix"))
      }
      if exists("notes"){
        step()
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:body-leading,sticky:true,align(center,it.body))
        front([Endnotes])
        set par(leading:body-size*.15,spacing:body-leading,first-line-indent:0pt)
        slot("notes")
      }
      if exists("bibliography"){
        step()
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:body-leading,sticky:true,align(center,it.body))
        front([Bibliography])
        render-bib(slot("bibliography"),size:body-size,leading:body-size*.15,entry-spacing:body-leading,hanging-indent:36pt)
      }
    }
  }
}
