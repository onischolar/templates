#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let field(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:[])
  let filled(x)=x not in (none,"",[],[ ],())
  let has(k)=filled(slot(k))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=names.join(", ")
  let thesis=field("degree_type")=="masters"
  let degree=if filled(field("degree")){field("degree")}else if thesis{"Master of Science"}else{"Doctor of Philosophy"}
  let typ=if thesis{"Thesis"}else{"Dissertation"}
  let font-code=field("font")
  let face=if font-code=="arial"{("Arial",)+latin-sans}else if font-code=="garamond"{("Garamond",)+latin-serif}else if font-code=="georgia"{("Georgia",)+latin-serif}else{latin-serif}
  let sz=if font-code=="arial"{10pt}else if font-code=="georgia"{11pt}else{12pt}
  let single=sz*0.15
  let dbl=sz*1.3
  let baseline=sz+dbl
  let real-body=("introduction","body","conclusion","appendix","notes","bibliography","vita").any(has)
  let full=real-body or ("abstract","glossary","abbreviations","acknowledgements","preface","dedication").any(has)
  let page-format=state("umkc-page","i")
  let seq(x)=x.at("children",default:(x,))
  let major(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let next()=pagebreak(weak:true)
  show: oni-academic-defaults.with(quote-inset:(left:.5in),continued:(none,none,none))
  set document(title:meta.title,author:names)
  set text(font:face,size:sz,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:dbl,spacing:dbl,first-line-indent:(amount:36pt,all:true),justify:false)
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
  let title-lines(s)=context{
    let words=upper(s).split(" ").filter(filled)
    let limit=324pt
    let line=""
    for w in words{
      let candidate=if line==""{w}else{line+" "+w}
      if measure(text(candidate)).width>limit and line!=""{
        line
        linebreak()
        limit=calc.max(120pt,measure(text(line)).width*.98)
        line=w
      }else{line=candidate}
    }
    line
  }
  {
    set par(first-line-indent:0pt)
    align(center,{
      if full or filled(author){
        v(54pt-sz)
        if filled(meta.title){title-lines(meta.title);parbreak()}
        v(1fr)
        upper("A "+typ+" IN")
        linebreak()
        field("program")
        parbreak()
        v(baseline)
        {
          set par(leading:single,spacing:single)
          [Presented to the Faculty of the University]
          linebreak()
          [of Missouri-Kansas City in partial fulfillment of]
          linebreak()
          [the requirements for the degree]
        }
        v(baseline)
        upper(degree)
        parbreak()
        v(1fr)
        if filled(author){
          [by]
          linebreak()
          upper(author)
          parbreak()
          if filled(field("prior_degrees")){
            set par(leading:single,spacing:single)
            for d in field("prior_degrees").split("\n").filter(filled){d;parbreak()}
          }
        }
        v(1fr)
        [Kansas City, Missouri]
        linebreak()
        field("year")
        v(39pt)
      }else if filled(meta.title){title-lines(meta.title)}
    })
  }
  if full{
    pagebreak()
    if field("copyright")!="blank" and filled(author){
      set par(leading:single,spacing:single,first-line-indent:0pt)
      align(center,{
        v(1fr)
        [© #field("year")]
        parbreak()
        upper(author)
        parbreak()
        [ALL RIGHTS RESERVED]
        v(125pt)
      })
    }
    pagebreak()
    set page(numbering:"i",footer:context align(center,counter(page).display(page-format.get())),footer-descent:6pt)
    counter(page).update(3)
    next()
    show heading:set text(size:sz,weight:"regular")
    let displayed-headings=heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5))
    show displayed-headings:set par(leading:single,spacing:single,first-line-indent:0pt)
    show displayed-headings:set block(sticky:true,above:dbl+sz/2,below:dbl)
    show heading.where(level:1):set align(center)
    let front(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,supplement:none,c)
    {
      set par(first-line-indent:0pt)
      align(center,{
        title-lines(meta.title)
        parbreak()
        v(baseline/2)
        if filled(author){[#author, Candidate for the #degree Degree];parbreak()}
        [University of Missouri-Kansas City#if filled(field("year")){[, #field("year")]}]
        parbreak()
        v(baseline/2)
        front([ABSTRACT])
        v(baseline/2)
      })
    }
    if has("abstract"){slot("abstract")}
    next()
    front([APPROVAL PAGE],listed:false)
    if not meta.is_blind and filled(author){
      [The faculty listed below, appointed by the Dean#if filled(field("school")){[ of #field("school")]}, have examined a #lower(typ) titled “#meta.title,” #if filled(author){[presented by #author, ]}candidate for the #degree degree, and certify that in their opinion it is worthy of acceptance.]
      parbreak()
      if filled(field("committee")){
        set par(leading:single,spacing:single,first-line-indent:0pt)
        align(center,{
          v(baseline)
          [Supervisory Committee]
          for m in field("committee").split("\n").filter(filled){v(baseline);m}
        })
      }
    }
    next()
    let entry-grid(it,name,prefix,indent:0pt)=block(width:100%,above:dbl,below:single,link(it.element.location(),pad(left:indent,grid(columns:(1fr,26pt),column-gutter:5pt,align:(left+top,right+bottom),[#prefix#name #box(width:1fr,repeat[.])],it.page()))))
    if real-body{
      front([CONTENTS],listed:false)
      {
        set par(first-line-indent:0pt,leading:single,spacing:single)
        show outline.entry:it=>{
          let e=it.element
          let name=if it.level==1{upper(it.body())}else{it.body()}
          let prefix=if it.level==1 and e.supplement==[Chapter]{[CHAPTER #it.prefix(). ]}else if it.level==1 and e.supplement==[Appendix]{[APPENDIX#if e.numbering!=none{[ #it.prefix()]}: ]}else{[]}
          entry-grid(it,name,prefix,indent:(it.level - 1)*36pt)
        }
        outline(title:none,target:heading.where(outlined:true),depth:6,indent:36pt)
      }
      next()
    }
    let list-page(c,selector)={
      front(c)
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:it=>entry-grid(it,it.body(),[#it.prefix(). ])
      outline(title:none,target:selector)
      next()
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0{list-page([LIST OF ILLUSTRATIONS],figure.where(kind:image,outlined:true))}
    context if query(figure.where(kind:table,outlined:true)).len()>0{list-page([LIST OF TABLES],figure.where(kind:table,outlined:true))}
    for (key,label) in (("abbreviations",[LIST OF ABBREVIATIONS]),("glossary",[GLOSSARY]),("acknowledgements",[ACKNOWLEDGMENTS]),("preface",[PREFACE]),("dedication",[DEDICATION])){
      if has(key) and (not meta.is_blind or key not in ("acknowledgements","dedication")){
        front(label,listed:key!="dedication")
        slot(key)
        next()
      }
    }
    if real-body{
      page-format.update("1")
      set page(numbering:"1")
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:none,supplement:none)
      show heading.where(level:1):set heading(numbering:"1",supplement:[Chapter])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:dbl+baseline,sticky:true,align(center,{
        if it.numbering!=none{[CHAPTER #context counter(heading).at(it.location()).first()];v(baseline)}
        upper(it.body)
      }))
      show heading.where(level:2):set align(center)
      show heading.where(level:2):set text(weight:"bold")
      show heading.where(level:3):set align(center)
      show heading.where(level:4):set align(left)
      show heading.where(level:4):set text(weight:"bold")
      show heading.where(level:5):set align(left)
      show heading.where(level:6):it=>text(weight:"bold")[#it.body. #h(.25em)]
      show quote.where(block:true):set block(above:dbl,below:dbl)
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show footnote.entry:set text(size:sz)
      set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
      show footnote.entry:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(numbering:"1",gap:6pt)
      set figure.caption(separator:[. ])
      set math.equation(numbering:"(1)")
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:dbl,below:dbl)
      show: oni-figures.with(layout:p=>{
        set par(leading:single,spacing:single,first-line-indent:0pt)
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
      let started=state("umkc-chapter",false)
      let chapter()=context{
        if started.get(){next()}
        started.update(true)
      }
      let content(c)=for x in seq(c){if major(x){chapter()};x}
      for (k,label) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
        if has(k){
          if not seq(slot(k)).any(major) and (k!="body" or not has("introduction")){chapter();heading(level:1,label)}
          content(oni-run-in-headings(slot(k),levels:(6,)))
        }
      }
      if has("appendix"){
        next()
        counter(heading).update(0)
        started.update(false)
        let count=seq(slot("appendix")).filter(major).len()
        show heading.where(level:1):set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:dbl+baseline,sticky:true,align(center,{
          [APPENDIX#if count>1{[ #context counter(heading).display("A")]}]
          v(baseline)
          upper(it.body)
        }))
        show figure.where(kind:table):set figure(numbering:n=>if count>1{[#numbering("A",counter(heading).get().first())#n]}else{[A#n]})
        counter(figure.where(kind:table)).update(0)
        if count==0{heading(level:1)[Supplementary materials]}
        for x in seq(slot("appendix")){
          if major(x){chapter();counter(figure.where(kind:table)).update(0)}
          x
        }
        next()
      }
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:dbl,sticky:true,align(center,it.body))
      if has("notes"){
        front([ENDNOTES])
        set par(leading:single,spacing:single,first-line-indent:0pt)
        slot("notes")
        next()
      }
      if has("bibliography"){
        next()
        front(field("reference_heading",d:"REFERENCES"))
        render-bib(slot("bibliography"),size:sz,leading:single,entry-spacing:dbl,hanging-indent:36pt)
        next()
      }
      if not meta.is_blind and has("vita"){
        front([VITA])
        slot("vita")
      }
    }
  }
}
