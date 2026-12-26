#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let val(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:[])
  let filled(x)=x not in (none,"",[],[ ],())
  let has(k)=filled(slot(k))
  let author=if meta.is_blind{""}else{meta.authors.map(a=>a.name).join(", ")}
  let doctoral=val("degree_type")=="doctoral"
  let degree=if filled(val("degree")){val("degree")}else if doctoral{"Doctor of Philosophy"}else{"Master of Science"}
  let typ=if doctoral{"Dissertation"}else{"Thesis"}
  let foot-copyright=val("copyright_style")=="footer"
  let date-year=val("date").match(regex("[0-9]{4}$"))
  let copyright-year=if filled(val("copyright_year")){val("copyright_year")}else if date-year!=none{date-year.text}else{""}
  let single=1.8pt
  let double=15.6pt
  let lead=27.6pt
  let full=("abstract","dedication","acknowledgements","abbreviations","glossary","introduction","body","conclusion","appendix","bibliography").any(has)
  let body-present=("introduction","body","conclusion","appendix","bibliography").any(has)
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let next()=pagebreak(weak:true)
  show:oni-academic-defaults
  set document(title:meta.title,author:if filled(author){(author,)}else{()})
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:double,spacing:double,first-line-indent:(amount:36pt,all:true),justify:false)
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
  {
    set par(first-line-indent:0pt,leading:double,spacing:double)
    align(center,{
      if full or filled(author){
        if has("cover-logo"){
          show image:set image(width:227pt,alt:"University of Dayton")
          show figure:set figure(numbering:none,outlined:false)
          show figure:set block(above:0pt,below:0pt)
          show figure.caption:_=>none
          block(width:227pt,height:103pt,align(center+horizon,slot("cover-logo")))
        }else{v(103pt)}
        v(if doctoral{28pt}else{66pt})
        if filled(meta.title){upper(meta.title);parbreak()}
        if filled(author){v(lead);author;parbreak()}
        v(lead)
        typ
        linebreak()
        [Submitted to: #if filled(val("school")){val("school")}else{[University of Dayton]}]
        linebreak()
        [In partial fulfillment of the requirements for the degree of]
        linebreak()
        degree
        linebreak()
        [University of Dayton]
        if filled(val("date")){linebreak();val("date")}
        parbreak()
        v(1fr)
        if not meta.is_blind and (filled(val("chair")) or filled(val("members"))){
          align(left,{
            [Approved By:]
            parbreak()
            let role(a,b)=grid(columns:(1fr,if doctoral{192pt}else{144pt}),column-gutter:16pt,align:left+top,a,b)
            if filled(val("chair")){role(val("chair"),[ #typ Committee Chair]);parbreak()}
            for x in val("members").split("\n").filter(filled){role(x,[#typ Committee Member]);parbreak()}
          })
        }
        v(26pt)
      }else if filled(meta.title){upper(meta.title)}
    })
  }
  if full{
    next()
    set page(numbering:"1",header-ascent:24.8pt,header:context {
      set par(first-line-indent:0pt,leading:single,spacing:single)
      grid(columns:(1fr,24pt),column-gutter:8pt,align:(left+top,right+top),upper(val("running_title")),counter(page).display("1"))
    },footer:if foot-copyright and filled(author){align(left,[©#if filled(copyright-year){[ #copyright-year,]} #author])}else{none},footer-descent:21.4pt)
    counter(page).update(2)
    next()
    if not foot-copyright{
      {
        set par(first-line-indent:0pt)
        v(1fr)
        if filled(author){align(center,[©#if filled(copyright-year){[ #copyright-year,]} #author, all rights reserved])}
        v(25pt)
      }
      next()
    }
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(leading:double,spacing:double,first-line-indent:0pt)
    show heading:set block(sticky:true,above:double+6.9pt,below:double)
    show heading.where(level:1):set align(center)
    let front(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,supplement:none,c)
    if has("abstract"){front([Abstract]);slot("abstract");next()}
    if not meta.is_blind and has("dedication"){
      front([Dedication])
      v(lead)
      text(style:"italic",slot("dedication"))
      next()
    }
    if not meta.is_blind and has("acknowledgements"){front([Acknowledgments]);slot("acknowledgements");next()}
    let outline-entry(it,c,prefix,indent:0pt)=block(width:100%,above:double,below:single,
      link(it.element.location(),pad(left:indent,grid(columns:(1fr,26pt),column-gutter:4pt,align:(left+top,right+bottom),[#prefix#c #box(width:1fr,repeat[.])],it.page()))))
    if body-present{
      front([Table of Contents],listed:false)
      {
        set par(first-line-indent:0pt,leading:single,spacing:single)
        show outline.entry:it=>{
          let e=it.element
          let pre=if it.level==1 and e.supplement==[Chapter]{[Chapter #it.prefix(): ]}else if it.level==1 and e.supplement==[Appendix]{[Appendix#if e.numbering!=none{[ #it.prefix()]}: ]}else{[]}
          outline-entry(it,it.body(),pre,indent:(it.level - 1)*24pt)
        }
        outline(title:none,target:heading.where(outlined:true),depth:5)
      }
      next()
    }
    let list-page(label,sel)={
      front(label)
      set par(first-line-indent:0pt,leading:single,spacing:single)
      show outline.entry:it=>outline-entry(it,it.body(),[#it.prefix(): ])
      outline(title:none,target:sel)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{list-page([List of Tables],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{list-page([List of Figures],figure.where(kind:image,outlined:true))}
    for (key,label) in (("abbreviations",[List of Abbreviations]),("glossary",[Glossary])){
      if has(key){front(label);slot(key);next()}
    }
    if body-present{
      counter(heading).update(0)
      set heading(numbering:none,supplement:none)
      show heading.where(level:1):set heading(numbering:"1",supplement:[Chapter])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:double,sticky:true,align(center,{
        if val("chapter_style")=="single"{
          [Chapter #context counter(heading).at(it.location()).first(): #it.body]
        }else{
          v(lead)
          [Chapter #context counter(heading).at(it.location()).first()]
          linebreak()
          it.body
        }
      }))
      show heading.where(level:2):set align(left)
      show heading.where(level:3):set text(style:"italic")
      show heading.where(level:4):set text(weight:"regular",style:"italic")
      set table(align:left+top)
      show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single)
      set figure(numbering:"1",gap:6pt)
      set figure.caption(separator:[: ])
      set math.equation(numbering:"(1)")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:double,below:double)
      show:oni-figures.with(layout:f=>{
        set par(first-line-indent:0pt,leading:single,spacing:single)
        if f.above{
          f.words
          block(width:100%,sticky:true,above:0pt,below:0pt,align(left,f.captions))
          v(4pt)
          f.body
        }else{
          f.body
          v(4pt)
          block(width:100%,above:0pt,below:0pt,align(left,f.captions))
        }
        if f.note!=none{block(width:100%,above:4pt,f.note)}
        f.footnotes
      })
      set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt),above:double,below:double)
      show quote.where(block:true):set par(first-line-indent:0pt,leading:single,spacing:single)
      let started=state("dayton-chapter",false)
      let chapter()=context{
        if started.get(){next()}
        started.update(true)
      }
      let content(c)=for item in seq(c){if major(item){chapter()};item}
      for (key,label) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
        if has(key){
          if not seq(slot(key)).any(major) and (key!="body" or not has("introduction")){chapter();heading(level:1,label)}
          content(slot(key))
        }
      }
      if has("appendix"){
        next()
        started.update(false)
        counter(heading).update(0)
        let count=seq(slot("appendix")).filter(major).len()
        show heading.where(level:1):set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:double,sticky:true,align(center,[Appendix#if count>1{[ #context counter(heading).display("A")]}: #it.body]))
        if count==0{heading(level:1)[Supplementary material]}
        content(slot("appendix"))
        next()
      }
      if has("bibliography"){
        next()
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:double,sticky:true,align(center,it.body))
        front([References])
        render-bib(slot("bibliography"),size:12pt,leading:single,entry-spacing:double,hanging-indent:36pt)
      }
    }
  }
}
