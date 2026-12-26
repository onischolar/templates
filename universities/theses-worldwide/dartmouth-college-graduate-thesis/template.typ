#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let val(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:[])
  let filled(x)=x not in (none,"",[],[ ],())
  let has(k)=filled(slot(k))
  let people=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=people.join(", ")
  let program=val("program",d:"standard")
  let mals=program=="mals"
  let eng=program=="engineering"
  let degree=if mals{"Master of Arts in Liberal Studies"}else if filled(val("degree")){val("degree")}else if val("degree_type")=="masters"{"Master of Science"}else{"Doctor of Philosophy"}
  let major-name=if eng{"Engineering Sciences"}else{val("major")}
  let size=int(val("body_size",d:"12"))*1pt
  let leading=if val("spacing")=="double"{1.3*size}else{calc.max(18pt-size,.5*size)}
  let single=.15*size
  let right=if val("folio_margin")=="narrow"{.75in}else{1in}
  let full=("abstract","preface","acknowledgements","contribution","introduction","body","conclusion","appendix","bibliography").any(has)
  let body-present=("introduction","body","conclusion","appendix","bibliography").any(has)
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let next()=pagebreak(weak:true)
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1.5in,right:right,top:1in,bottom:1in),header:none,footer:none,numbering:none)
  set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
  {
    set block(above:0pt,below:0pt)
    align(center,{
      if full or filled(author){
        v(20pt)
        strong(upper(meta.title))
        v(27pt)
        [A Thesis#linebreak()Submitted to the Faculty#linebreak()in partial fulfillment of the requirements for the#linebreak()degree of]
        v(13.8pt)
        degree
        if not mals and filled(major-name){v(13.8pt);[in];v(13.8pt);major-name}
        if filled(author){v(13.8pt);[by #author]}
        v(13.8pt)
        if eng{[Thayer School of Engineering];linebreak()}
        [Guarini School of Graduate and Advanced Studies#linebreak()Dartmouth College#linebreak()Hanover, New Hampshire]
        if filled(val("defense")){v(13.8pt);val("defense")}
      }else if filled(meta.title){strong(upper(meta.title))}
    })
    if full or filled(author){
      v(16pt)
      let member(s,role:none)=block(width:100%,sticky:true,{
        line(length:100%,stroke:.6pt)
        v(2pt)
        if role!=none{[#role #s]}else{s}
      })
      if not meta.is_blind{
        grid(columns:(1fr,1fr),column-gutter:14pt,align:(left+bottom,left+top),
          [
            #if filled(val("dean")){
              member(val("dean"))
              linebreak()
              [Dean of the Guarini School of Graduate and Advanced Studies]
            }
          ],
          [
            #underline(if mals{[Thesis Advisors:]}else{[Examining Committee:]})
            #if filled(val("chair")){v(16pt);member(val("chair"),role:if mals{none}else{[(chair)]})}
            #for n in val("committee").split("\n").filter(filled){v(18pt);member(n)}
          ])
      }
    }
  }
  if full{
    next()
    // The unnumbered second leaf is mandatory, even when copyright notice is omitted.
    page(paper:"us-letter",margin:(left:1.5in,right:right,top:1in,bottom:1in),numbering:none,header:none,footer:none,{
      if val("copyright")=="notice" and filled(author){
        align(center+horizon,[
          © #if filled(val("year")){[#val("year") ]}#author
          #if filled(val("license")){linebreak();val("license")}
        ])
      }
    })
    set page(numbering:"i",footer:context align(center,move(dx:(right - 1.5in)/2,text(size:size,counter(page).display("i")))),footer-descent:10pt)
    counter(page).update(2)
    next()
    set text(size:size)
    set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
    set heading(numbering:none,supplement:none)
    show heading:set text(size:size,weight:"bold")
    show heading:set par(leading:leading,spacing:leading,first-line-indent:0pt)
    show heading:set block(above:leading+size*.5,below:leading,sticky:true)
    show heading.where(level:1):set align(center)
    let front(t,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,supplement:none,t)
    if has("abstract"){front([Abstract]);slot("abstract");next()}
    if not meta.is_blind and (has("preface") or has("acknowledgements")){
      front([Preface])
      if has("preface"){slot("preface")}
      if has("acknowledgements"){
        if has("preface"){heading(level:2,numbering:none,outlined:false)[Acknowledgements]}
        slot("acknowledgements")
      }
      next()
    }
    if has("contribution"){
      front([Author Contributions and Copyright])
      slot("contribution")
      next()
    }
    if body-present{
      front([Table of Contents],listed:false)
      {
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        show outline.entry:set text(weight:"regular")
        show outline.entry:set block(above:4pt,below:4pt)
        show outline.entry:it=>{
          let e=it.element
          let pre=if it.level==1 and e.supplement==[Appendix]{if e.numbering==none{[Appendix:]}else{[Appendix #it.prefix():]}}else if e.numbering==none{none}else if it.level==1 and e.supplement==[Chapter]{[Chapter #it.prefix().]}else{it.prefix()}
          link(e.location(),it.indented(pre,[#it.body() #box(width:1fr,repeat([.],gap:.15em)) #it.page()]))
        }
        outline(title:none,target:heading.where(outlined:true),depth:3,indent:18pt)
      }
      next()
    }
    let lists(t,s)={
      front(t)
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      show outline.entry:set text(weight:"regular")
      outline(title:none,target:s)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{lists([List of Tables],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{lists([List of Illustrations],figure.where(kind:image,outlined:true))}
    if body-present{
      set page(numbering:"1",footer:context align(center,move(dx:(right - 1.5in)/2,text(size:size,counter(page).display("1")))))
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading.where(level:1):set heading(numbering:"1",supplement:[Chapter])
      show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:leading,align(center,[Chapter #context counter(heading).at(it.location()).first(). #it.body]))
      show heading.where(level:2):set align(left)
      show heading.where(level:3):set text(style:"italic")
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(numbering:"1",gap:4pt)
      set figure.caption(separator:[. ])
      set math.equation(numbering:"(1)")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:leading,below:leading)
      show:oni-figures.with(layout:f=>{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        if f.above{
          f.words
          block(width:100%,sticky:true,above:0pt,below:0pt,align(left,f.captions))
          v(4pt)
          f.body
        }else{
          f.body
          v(4pt)
          block(width:100%,above:0pt,below:0pt,align(center,f.captions))
        }
        if f.note!=none{block(width:100%,above:4pt,f.note)}
        f.footnotes
      })
      set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt),above:leading,below:leading)
      let started=state("dartmouth-chapter",false)
      let chapter()=context{if started.get(){next()};started.update(true)}
      let contents(c)=for x in seq(c){if major(x){chapter()};x}
      for (k,title) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
        if has(k){
          if not seq(slot(k)).any(major) and (k!="body" or not has("introduction")){chapter();heading(level:1,title)}
          contents(slot(k))
        }
      }
      if has("appendix"){
        next()
        started.update(false)
        counter(heading).update(0)
        let total=seq(slot("appendix")).filter(major).len()
        set heading(numbering:if total>1{"A.1"}else{none})
        show heading.where(level:1):set heading(numbering:if total>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:leading,align(center,[Appendix#if total>1{[ #context counter(heading).display("A")]}: #it.body]))
        if total==0{heading(level:1)[Supplementary material]}
        contents(slot("appendix"))
      }
      if has("bibliography"){
        next()
        show heading.where(level:1):it=>block(width:100%,sticky:true,above:0pt,below:leading,align(center,it.body))
        front([References])
        render-bib(slot("bibliography"),size:size,leading:single,entry-spacing:size+single,hanging-indent:36pt)
      }
    }
  }
}
