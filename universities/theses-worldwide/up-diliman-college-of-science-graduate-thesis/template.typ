#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doctor=p("degree",default:"master")=="doctoral"
  let kind=if doctor{"dissertation"}else{"thesis"}
  let Kind=if doctor{"Dissertation"}else{"Thesis"}
  let credential=if has(p("credential")){p("credential")}else if doctor{"Doctor of Philosophy"}else{"Master of Science"}
  let classification=p("classification",default:"F")
  let chapter-style=p("chapter_number",default:"arabic")
  let chapter-figures=p("figure_number",default:"continuous")=="chapter"
  let facing=p("binding",default:"single")=="facing"
  let topnum=p("page_position",default:"bottom")=="top"
  let output=p("output",default:"manuscript")
  let lead=15.6pt
  let next()=pagebreak(weak:true)
  let c(body)=block(width:100%,align(center,body))
  let hn(..ns)={
    let n=ns.pos()
    if n.len()==1{
      [Chapter #numbering(if chapter-style=="roman"{"I"}else{"1"},n.first())]
    }else{numbering(if chapter-style=="roman"{"I.1"}else{"1.1"},..n)}
  }
  let fn(n)=if chapter-figures{[#counter(heading).get().first().#n]}else{str(n)}
  let af(n)=[#numbering("A",counter(heading).get().first()).#n]
  let marker(i,last)=if i==0{none}else{
    block(width:100%,inset:(bottom:6pt),context{
      let tables=query(selector(figure.where(kind:table)).before(here()))
      if tables.len()>0{
        let data=oni-parts(tables.last())
        if data!=none{align(left,[#data.number. (Continued) #data.title])}else{[(Continued)]}
      }else{[(Continued)]}
    })
  }
  show: oni-academic-defaults.with(continued:marker,table-align:left)
  show: oni-figures.with(layout:q=>{
    if q.above{q.captions;q.words;q.body}else{q.body;q.captions}
    if q.note!=none{
      block(width:100%,above:4pt,{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
        align(left,q.note)
      })
    }
    q.footnotes
  })
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:latin-serif,lang:meta.lang_code,size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:lead,spacing:lead,justify:false)
  set page(paper:"a4",binding:left,margin:if facing{(inside:1.5in,outside:1in,top:1in,bottom:1in)}else{(left:1.5in,right:1in,top:1in,bottom:1in)},numbering:none,header:none,footer:none)
  let folio(fmt)=context{
    let even=facing and calc.rem(here().page(),2)==0
    if topnum{
      let first=if fmt=="1"{query(<upd-main-start>).first(default:none)}else{none}
      let number=if first==none{counter(page).display(fmt)}else{numbering(fmt,here().page()-first.location().page()+1)}
      align(if even{left}else{right},number)
    }
    else{align(center,move(dx:if even{18pt}else{-18pt},dy:-12pt,counter(page).display(fmt)))}
  }
  let reset-figs()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  if output=="bound-cover"{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    v(50pt)
    c(upper(meta.title))
    v(1fr)
    if has(author){c(upper(author))}
    v(1fr)
    if has(p("institute")){c(upper(p("institute")))}
    c([College of Science \
       University of the Philippines \
       Diliman, Quezon City])
    v(1fr)
    if has(p("graduation")){c(upper(p("graduation")))}
  }else{
    {
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      if has(s("logo")){
        {
          set figure(numbering:none,outlined:false)
          show figure:it=>{
            let q=oni-parts(it)
            if q==none{it}else{q.body}
          }
          show image:set image(width:27mm)
          c(s("logo"))
        }
      }else{v(27mm)}
      v(12pt)
      c(strong[UNIVERSITY OF THE PHILIPPINES])
      v(13pt)
      c(strong(credential))
      v(13pt)
      if has(author){c(strong(author));v(13pt)}
      c(strong(emph(meta.title)))
      v(28pt)
      if named and has(p("advisor")){
        c([#Kind Adviser:])
        c(strong(p("advisor")))
        if has(p("institute")){c(strong(p("institute")))}
        c(strong[University of the Philippines Diliman])
      }
      if named and has(p("co_adviser")){v(10pt);c([Co-adviser: #p("co_adviser")])}
      v(1fr)
      c([Month and Year of Graduation])
      if has(p("graduation")){c(p("graduation"))}
      v(32pt)
      c([#Kind Classification:])
      c(strong(classification))
      v(20pt)
      c(emph(if classification=="F"{[This #kind is available to the public.]}else{[This #kind is not available to the public. Please ask the library for assistance.]}))
      v(18pt)
    }
    next()
    if named and has(author){
      {
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        c(strong[HONOR CODE])
        v(36pt)
        if has(s("declaration")){s("declaration")}else{
          [By submitting this #kind, I affirm that I uphold the core values of Honor and Excellence as codified in the University of the Philippines Code of Student Conduct. This work adheres to the highest standards of academic integrity wherein scholarly sources have been attributed accurately; data has been collected and analyzed in accordance with established academic and scientific practices; and results have been reported in a scholarly and transparent manner.]
        }
        v(60pt)
        block(width:75mm,{
          line(length:75mm,stroke:.5pt)
          parbreak()
          author
          parbreak()
          [Name and Signature of Student]
        })
      }
      next()
    }
    counter(page).update(2)
    set page(numbering:"i",number-align:if topnum{top+right}else{bottom+center},
      header:if topnum{folio("i")}else{none},header-ascent:0pt,
      footer:if topnum{none}else{folio("i")},footer-descent:0pt)
    if named and has(author){
      {
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
        let sign(name,role)=block(width:100%,align(right,block(width:84mm,breakable:false,above:4pt,below:4pt,align(center,{
          v(28pt)
          line(length:74mm,stroke:.5pt)
          parbreak()
          if has(name){upper(name);parbreak()}
          role
        }))))
        if has(s("approval")){s("approval")}else{
          [This is to certify that this #kind entitled #strong(meta.title), prepared and submitted by #author in partial fulfillment of the requirements for the degree of #credential, is hereby accepted.]
          sign(p("advisor"),[#Kind Adviser])
          if has(p("co_adviser")){sign(p("co_adviser"),[Co-adviser])}
          for reader in p("readers").split(regex("\s*;\s*")).filter(x=>x!=""){sign(reader,[Reader])}
          if not has(p("readers")){sign("",[Reader])}
          if has(p("institute")){[#p("institute") endorses acceptance of this #kind in partial fulfillment of the requirements for the degree of #credential.]}else{[The institute endorses acceptance of this #kind in partial fulfillment of the requirements for the degree of #credential.]}
          sign(p("director"),[Director / Chair / Coordinator])
          [This #kind is hereby officially accepted in partial fulfillment of the requirements for the degree of #credential.]
          sign(p("dean"),[Dean, College of Science])
        }
      }
      next()
    }
    set heading(numbering:none)
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(sticky:true,above:0pt,below:lead)
    show heading.where(level:2):set align(center)
    show heading.where(level:2):set block(sticky:true,above:lead,below:lead)
    show heading.where(level:3):set align(left)
    show heading.where(level:3):set block(sticky:true,above:lead,below:lead)
    show heading.where(level:4):set text(style:"italic",weight:"regular")
    show heading.where(level:4):set align(left)
    show heading.where(level:4):set block(sticky:true,above:lead,below:lead)
    show heading.where(level:1,numbering:hn):it=>{
      next()
      if chapter-figures{reset-figs()}
      context block(width:100%,sticky:true,above:0pt,below:lead,{
        set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
        align(center,[#upper(counter(heading).display(it.numbering)) \ #upper(it.body)])
      })
    }
    let section(title,body,listed:true)={
      heading(level:1,numbering:none,outlined:listed,title)
      body
      next()
    }
    if named and has(s("copyright")){section([COPYRIGHT],s("copyright"),listed:false)}
    if named and has(s("dedication")){section([DEDICATION],s("dedication"),listed:false)}
    if named and has(s("acknowledgements")){section([ACKNOWLEDGMENTS],s("acknowledgements"))}
    if named and has(s("vita")){section([CURRICULUM VITAE],s("vita"))}
    if has(s("abstract")){section([ABSTRACT],s("abstract"))}
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:fn)
    show figure.where(kind:table):set figure(supplement:[Table],numbering:fn)
    show figure.where(kind:"plate"):set figure(supplement:[Plate],numbering:"I")
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:cap=>block(width:100%,sticky:cap.position==top,above:4pt,below:4pt,{
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
      align(left,[#cap.supplement#if cap.numbering!=none{[ ];cap.counter.display(cap.numbering)}. #cap.body])
    })
    show figure:set block(above:lead,below:lead)
    set table(align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    show table.cell:set align(left+top)
    show table.cell:set footnote(numbering:"a")
    set math.equation(numbering:n=>[(#fn(n))],supplement:[Equation])
    show math.equation:set block(above:lead,below:lead)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    show footnote.entry:it=>if topnum{it}else{block(breakable:true,inset:(bottom:20pt),it)}
    show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
    show quote.where(block:true):set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    show ref:it=>{
      let e=it.element
      if e!=none and e.func()==heading and e.level==1 and e.numbering==hn{
        link(it.target,[Chapter #numbering(if chapter-style=="roman"{"I"}else{"1"},counter(heading).at(e.location()).first())])
      }else if e!=none and e.func()==heading and e.numbering=="A"{
        link(it.target,if query(heading.where(level:1,numbering:"A")).len()==1{[Appendix]}else{[Appendix #numbering("A",counter(heading).at(e.location()).first())]})
      }else if e!=none and e.func()==heading and e.numbering==none{link(it.target,e.body)}else{it}
    }
    context if query(heading.where(outlined:true)).len()>0{
      section([TABLE OF CONTENTS],{
        set par(first-line-indent:0pt,leading:0pt,spacing:lead)
        show outline.entry:e=>{
          let el=e.element
          let prefix=if el.func()==heading and el.numbering=="A"{
            if query(heading.where(level:1,numbering:"A")).len()==1{[Appendix]}else{[Appendix #e.prefix()]}
          }else{e.prefix()}
          link(el.location(),e.indented(prefix,[#e.body() #box(width:1fr,e.fill) #e.page()]))
        }
        outline(title:none,depth:4,indent:0.25in)
      },listed:false)
    }
    let figlist(title,kind)=context if query(figure.where(kind:kind,outlined:true)).len()>0{
      section(title,{
        set par(first-line-indent:0pt,leading:0pt,spacing:lead)
        outline(title:none,target:figure.where(kind:kind,outlined:true))
      })
    }
    figlist([LIST OF TABLES],table)
    figlist([LIST OF FIGURES],image)
    figlist([LIST OF PLATES],"plate")
    if has(s("abbreviations")){section([LIST OF ABBREVIATIONS AND SYMBOLS],s("abbreviations"))}
    if has(s("preface")){section([PREFACE],s("preface"))}
    set page(numbering:"1",number-align:if topnum{top+right}else{bottom+center},
      header:if topnum{folio("1")}else{none},header-ascent:0pt,
      footer:if topnum{none}else{folio("1")},footer-descent:0pt)
    counter(page).update(1)
    [#metadata(none)<upd-main-start>]
    counter(heading).update(0)
    reset-figs()
    {
      set heading(numbering:hn,supplement:[Chapter])
      s("body")
    }
    if has(s("appendix")){
      next()
      {
        counter(heading).update(0)
        set heading(numbering:"A",supplement:[Appendix])
        show heading.where(level:1,numbering:"A"):it=>{
          next()
          if chapter-figures{reset-figs()}
          context block(width:100%,sticky:true,above:0pt,below:lead,{
            set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
            align(center,[
              APPENDIX#if query(heading.where(level:1,numbering:"A")).len()>1{[ #counter(heading).display("A")]} \
              #upper(it.body)
            ])
          })
        }
        context if query(heading.where(level:1,numbering:"A")).len()==0{
          heading(level:1,numbering:none,[APPENDIX])
        }
        if chapter-figures{
          show figure.where(kind:image):set figure(numbering:af)
          show figure.where(kind:table):set figure(numbering:af)
          set math.equation(numbering:n=>[(#af(n))])
          s("appendix")
        }else{s("appendix")}
      }
    }
    if has(s("notes")){next();section([NOTES],s("notes"))}
    if has(s("glossary")){next();section([GLOSSARY],s("glossary"))}
    if has(s("bibliography")) or has(s("bib_manual")){
      next()
      section([REFERENCES],{
        set par(first-line-indent:0pt,leading:0pt,spacing:lead)
        render-bib(s("bibliography"),leading:0pt,entry-spacing:lead,hanging-indent:0.5in)
      })
    }
    if has(s("index")){section([INDEX],s("index"))}
  }
}
