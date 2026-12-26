#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let val(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:[])
  let filled(c)=c not in (none,"",[],[ ],())
  let has(k)=filled(slot(k))
  let people=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=people.join(", ")
  let doctoral=val("degree_type")!="masters"
  let degree=if filled(val("degree")){val("degree")}else if doctoral{"Doctor of Philosophy"}else{"Master of Science"}
  let size=int(val("body_size",d:"12"))*1pt
  let leading=1.3*size
  let single=.15*size
  let full=("abstract","acknowledgements","introduction","body","conclusion","appendix","bibliography","vita").any(has)
  let content-present=("abstract","introduction","body","conclusion","appendix","bibliography","vita").any(has)
  let next()=pagebreak(weak:true)
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let font=("Times New Roman",)+latin-serif
  let title-width=432pt
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:font,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:(left:1.5in,right:1in,top:1in,bottom:1in),header:none,footer:none,numbering:none)
  set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
  {
    set block(above:0pt,below:0pt)
    let region(h,c)=context block(width:100%,height:calc.max(h,measure(c,width:title-width).height),align(center,c))
    if full or filled(author){
      v(if doctoral{82pt}else{54.4pt})
      region(55.2pt,meta.title)
      region(if doctoral{55.2pt}else{41.4pt},if filled(author){[by]}else{[]})
      region(96.6pt,author)
      let phrase={
        set par(leading:if doctoral{1.8pt}else{15.6pt},spacing:if doctoral{1.8pt}else{15.6pt})
        if not doctoral{[A Thesis];linebreak()}
        [Presented to the Graduate and Research Committee#linebreak()of Lehigh University#linebreak()in Candidacy for the Degree of#linebreak()#degree]
      }
      region(if doctoral{96.6pt}else{165.6pt},phrase)
      region(if doctoral{55.2pt}else{27.6pt},if filled(val("major")){if doctoral{[In]}else{[in]}}else{[]})
      region(if doctoral{96.6pt}else{69pt},val("major"))
      region(if doctoral{41.4pt}else{27.6pt},[Lehigh University])
      align(center,val("conferral"))
    }else if filled(meta.title){align(center,meta.title)}
  }
  if full{
    next()
    set page(margin:(left:1.5in,right:1in,top:1in,bottom:1.45in),numbering:"i",
      footer:context align(center,text(size:12pt,counter(page).display("i"))),footer-descent:2.2pt)
    counter(page).update(2)
    next()
    v(if doctoral{275.2pt}else{233.8pt})
    if filled(author){
      align(center,[© #val("copyright_year") Copyright#linebreak()#author])
    }
    next()
    let line-field(c,w:162pt)=block(width:100%,sticky:true,{
      line(length:w,stroke:.5pt)
      v(1.8pt)
      c
    })
    v(if doctoral{68.2pt}else{54.4pt})
    if doctoral{
      {set par(first-line-indent:(amount:22.5pt,all:true));[Approved and recommended for acceptance as a dissertation in partial fulfillment of the requirements for the degree of #degree.]}
      v(13.8pt)
      if filled(author){author;linebreak()}
      meta.title
      v(40pt)
      grid(columns:(240pt,1fr),column-gutter:12pt,align:(left+top,left+top),
        [
          #line-field(if filled(val("defense")){[#val("defense")#linebreak()Defense Date]}else{[Defense Date]})
          #v(54pt)
          #line-field(if filled(val("approval_date")){[#val("approval_date")#linebreak()Approved Date]}else{[Approved Date]})
        ],
        [
          #v(27.6pt)
          #line-field(if not meta.is_blind and filled(val("advisor")){[#val("advisor")#linebreak()Dissertation Director]}else{[Dissertation Director]})
          #v(27.6pt)
          Committee Members:
          #if not meta.is_blind{
            if filled(val("chair")){v(23pt);line-field([#val("chair")#linebreak()Committee Chair])}
            for m in val("committee").split("\n").filter(filled){v(21pt);line-field({for part in m.split("|").map(str.trim){part;linebreak()}})}
          }
        ])
    }else{
      [Thesis is accepted and approved in partial fulfillment of the requirements for the #degree#if filled(val("major")){[ in #val("major")]}.]
      v(34pt)
      meta.title
      if filled(author){linebreak();author}
      v(58pt)
      grid(columns:(240pt,1fr),column-gutter:12pt,align:(left+top,left+top),
        [
          #line-field(if filled(val("approval_date")){[#val("approval_date")#linebreak()Date Approved]}else{[Date Approved]})
        ],
        [
          #v(41.4pt)
          #line-field(if not meta.is_blind and filled(val("advisor")){[#val("advisor")#linebreak()Thesis Director/Advisor]}else{[Thesis Director/Advisor]})
          #if not meta.is_blind and filled(val("coadvisor")){v(32pt);line-field([#val("coadvisor")#linebreak()Thesis Co-Advisor])}
          #v(32pt)
          #line-field(if not meta.is_blind and filled(val("department_chair")){[#val("department_chair")#linebreak()Department Chair]}else{[Department Chair]})
        ])
    }
    next()
    set page(margin:(left:1.5in,right:1in,top:1in,bottom:1.25in),footer-descent:2.2pt,
      footer:context align(center,text(size:12pt,counter(page).display("i"))))
    next()
    set text(size:size)
    set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
    set heading(numbering:none,supplement:none)
    show heading:set text(size:12pt,weight:"regular")
    show heading:set par(leading:leading,spacing:leading,first-line-indent:0pt)
    show heading:set block(above:leading+size*.5,below:leading,sticky:true)
    show heading.where(level:1):set align(center)
    let front(t,listed:true)=heading(level:1,numbering:none,supplement:none,outlined:listed,bookmarked:true,t)
    if not meta.is_blind and has("acknowledgements"){
      front([ACKNOWLEDGMENTS],listed:false)
      slot("acknowledgements")
      next()
    }
    if content-present{
      v(6.4pt)
      front([TABLE OF CONTENTS],listed:false)
      v(41.4pt)
      {
        set par(leading:leading,spacing:leading,first-line-indent:0pt)
        show outline.entry:it=>{
          let h=it.element
          let label=if h.body==[LIST OF TABLES]{[List of Tables]}else if h.body==[LIST OF FIGURES]{[List of Figures]}else if h.body==[ABSTRACT]{[Abstract]}else if h.supplement==[Appendix] and it.level==1{if h.numbering==none{[Appendix: #h.body]}else{[Appendix #it.prefix(): #h.body]}}else if h.numbering!=none{[#it.prefix() #it.body()]}else{h.body}
          block(width:100%,above:leading,below:0pt,link(h.location(),grid(columns:(331.2pt,1fr),align:(left+top,left+top),pad(left:7.2pt+18pt*(it.level - 1),right:8pt,label),it.page())))
        }
        outline(title:none,target:heading.where(outlined:true),depth:3)
      }
      next()
    }
    let lists(title,s)={
      v(if title==[LIST OF TABLES]{26pt}else{14.4pt})
      front(title)
      v(12pt)
      set par(leading:leading,spacing:leading,first-line-indent:0pt)
      show outline.entry:it=>block(width:100%,above:leading,below:0pt,link(it.element.location(),grid(columns:(331.2pt,1fr),align:(left+top,left+top),pad(right:8pt,[#it.prefix() #it.body()]),it.page())))
      outline(title:none,target:s)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{lists([LIST OF TABLES],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{lists([LIST OF FIGURES],figure.where(kind:image,outlined:true))}
    if content-present{
      set page(numbering:"1",footer:context align(center,text(size:12pt,counter(page).display("1"))))
      counter(page).update(1)
      next()
      if has("abstract"){
        {
          show heading.where(level:1):set text(size:10pt,weight:"regular")
          front([ABSTRACT])
          slot("abstract")
        }
        next()
      }
      counter(heading).update(0)
      set heading(numbering:"1.1",supplement:[Section])
      show heading:set text(size:size,weight:"bold")
      show heading:set par(leading:leading,spacing:leading,first-line-indent:0pt)
      show heading:set block(above:leading+size*.5,below:leading,sticky:true)
      show heading.where(level:1):set heading(numbering:"1",supplement:[Chapter])
      show heading.where(level:1):set block(above:0pt,below:leading)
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
      set footnote.entry(indent:0pt,clearance:10pt,gap:3pt)
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      show quote.where(block:true):set par(leading:single,spacing:single,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt),above:leading,below:leading)
      let started=state("lehigh-chapter",false)
      let chapter()=context{if started.get(){next()};started.update(true)}
      let contents(c)=for x in seq(c){if major(x){chapter()};x}
      for (k,t) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
        if has(k){
          if not seq(slot(k)).any(major) and (k!="body" or not has("introduction")){chapter();heading(level:1,t)}
          contents(slot(k))
        }
      }
      if has("bibliography"){
        next()
        front([Bibliography])
        render-bib(slot("bibliography"),size:size,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if has("appendix"){
        next()
        started.update(false)
        counter(heading).update(0)
        let total=seq(slot("appendix")).filter(major).len()
        set heading(numbering:if total>1{"A.1"}else{none})
        show heading.where(level:1):set heading(numbering:if total>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:leading,sticky:true,align(center,[Appendix#if total>1{[ #context counter(heading).display("A")]}: #it.body]))
        if total==0{heading(level:1)[Supplementary material]}
        contents(slot("appendix"))
      }
      if not meta.is_blind and has("vita"){
        next()
        show heading.where(level:1):it=>block(width:100%,above:0pt,below:leading,sticky:true,align(center,it.body))
        front([Vita])
        slot("vita")
      }
    }
  }
}
