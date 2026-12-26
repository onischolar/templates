#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let val(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:[])
  let filled(c)=c not in (none,"",[],[ ],())
  let has(k)=filled(slot(k))
  let authors=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let author=authors.join(", ")
  let doctoral=val("degree_type")!="masters"
  let degree=if filled(val("degree")){val("degree")}else if doctoral{"Doctor of Philosophy"}else{"Master of Arts"}
  let doc=if doctoral{"dissertation"}else{"thesis"}
  let font=if val("font")=="calibri"{("Calibri",)+latin-sans}else{("Arial",)+latin-sans}
  let full=("abstract","acknowledgements","introduction","body","conclusion","appendix","bibliography","abbreviations","symbols","original-composition").any(has)
  let body-present=("introduction","body","conclusion","appendix","bibliography","original-composition").any(has)
  let next()=pagebreak(weak:true)
  let seq(c)=c.at("children",default:(c,))
  let major(c)=c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  show:oni-academic-defaults.with(table-align:left)
  set document(title:meta.title,author:authors)
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none,footer-descent:2pt)
  set text(font:font,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  {
    set block(above:0pt,below:0pt)
    align(center,{
      {set par(leading:5.6pt);text(size:28pt,meta.title)}
      if full or filled(author){
        v(17pt)
        [A #if doctoral{[Dissertation]}else{[Master's Thesis]}]
        parbreak()
        [Presented to]
        parbreak()
        [The Faculty of Brandeis University]
        if filled(val("department")){parbreak();val("department")}
        if not meta.is_blind and filled(val("advisor")){parbreak();[#val("advisor"), Advisor]}
        parbreak()
        {
          set par(leading:1.8pt)
          [In Partial Fulfillment#linebreak()of the Requirements for the Degree#linebreak()#degree]
        }
        if filled(author){parbreak();[by];parbreak();author}
        if filled(val("conferral")){parbreak();val("conferral")}
      }
    })
  }
  if full{
    next()
    if doctoral{
      [This dissertation, directed and approved by #if filled(author){[#author's]}else{[the author's]} Committee, has been accepted and approved by the Faculty of Brandeis University in partial fulfillment of the requirements for the degree of:]
      parbreak()
      pad(left:216pt,strong(upper(degree)))
      v(14.4pt)
      if filled(val("provost")){pad(left:216pt,[#val("provost"), Vice Provost for Graduate Affairs])}
      v(22.2pt)
      [Dissertation Committee:]
      if not meta.is_blind{
        v(15.6pt)
        {
          set par(leading:1.8pt,spacing:1.8pt)
          for c in val("committee").split("\n").filter(filled){c;parbreak()}
        }
      }
      next()
    }
    set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:2pt)
    counter(page).update(if doctoral{3}else{2})
    next()
    set heading(numbering:none,supplement:none)
    show heading:set text(size:20pt,weight:"regular")
    show heading:set par(leading:7.6pt,spacing:7.6pt,first-line-indent:0pt)
    show heading:set block(above:19.8pt,below:15.6pt,sticky:true)
    show heading.where(level:1):set align(center)
    let front(title,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,supplement:none,title)
    if not meta.is_blind and has("acknowledgements"){
      front([Acknowledgements])
      pad(left:36pt,slot("acknowledgements"))
      next()
    }
    if has("abstract"){
      front([ABSTRACT])
      v(11pt)
      align(center,{
        meta.title
        v(15.6pt)
        {
          set par(leading:1.8pt)
          [A #doc presented to the Faculty of Brandeis University#linebreak()Waltham, Massachusetts]
        }
        if filled(author){parbreak();[By #author]}
      })
      v(15.6pt)
      slot("abstract")
      next()
    }
    if body-present{
      front([Table of Contents],listed:false)
      {
        set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
        show outline.entry:set text(size:12pt,weight:"regular")
        show outline.entry:set block(above:12.6pt,below:5pt)
        show outline.entry:it=>{
          let e=it.element
          let unit=if it.level==1 and e.supplement==[Chapter]{[Chapter]}else if it.level==1 and e.supplement==[Appendix]{[Appendix]}else{none}
          let prefix=if unit==none{it.prefix()}else if e.numbering==none{[ #unit:]}else{[#unit #it.prefix():]}
          link(e.location(),it.indented(prefix,[#it.body() #box(width:1fr,repeat([.],gap:.12em)) #it.page()]))
        }
        outline(title:none,target:heading.where(outlined:true),depth:3,indent:11pt)
      }
      next()
    }
    let list(title,sel)={
      front(title)
      set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
      show outline.entry:set text(size:12pt,weight:"regular")
      outline(title:none,target:sel)
      next()
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0{list([List of Tables],figure.where(kind:table,outlined:true))}
    context if query(figure.where(kind:image,outlined:true)).len()>0{list([List of Figures],figure.where(kind:image,outlined:true))}
    for (k,title) in (("abbreviations",[List of Abbreviations]),("symbols",[List of Symbols])){
      if has(k){front(title);slot(k);next()}
    }
    if body-present{
      set page(numbering:"1",footer:context align(center,counter(page).display("1")),footer-descent:2pt)
      counter(page).update(1)
      next()
      counter(heading).update(0)
      set par(leading:15.6pt,spacing:28pt,first-line-indent:0pt,justify:false)
      set heading(numbering:none,supplement:[Section])
      show heading:set text(size:16pt,weight:"regular")
      show heading:set par(leading:9.6pt,spacing:9.6pt,first-line-indent:0pt)
      show heading:set block(sticky:true,above:24pt,below:15.6pt)
      show heading.where(level:1):set heading(numbering:"1",supplement:[Chapter])
      show heading.where(level:1):set text(size:20pt)
      show heading.where(level:1):set block(above:0pt,below:15.6pt)
      show heading.where(level:1):set align(center)
      show heading.where(level:1):it=>block(sticky:true,width:100%,above:0pt,below:15.6pt,align(center,[Chapter #context counter(heading).at(it.location()).first(): #it.body]))
      set table(stroke:.5pt,align:left+top)
      show table.cell:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
      set figure(numbering:"1",gap:4pt)
      set figure.caption(separator:[: ])
      set math.equation(numbering:"(1)")
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure:set block(above:15.6pt,below:15.6pt)
      show:oni-figures.with(layout:f=>{
        set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
        if f.above{
          f.words
          block(width:100%,sticky:true,above:0pt,below:0pt,align(left,f.captions))
          v(4pt)
          align(left,f.body)
        }else{
          f.body
          v(4pt)
          block(width:100%,above:0pt,below:0pt,align(center,emph(f.captions)))
        }
        if f.note!=none{block(width:100%,above:4pt,f.note)}
        f.footnotes
      })
      show footnote.entry:set text(size:10pt)
      show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
      set footnote.entry(indent:0pt,clearance:12pt,gap:3pt)
      show quote.where(block:true):set text(size:11pt)
      show quote.where(block:true):set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
      show quote.where(block:true):set block(inset:(left:36pt),above:15.6pt,below:15.6pt)
      let started=state("brandeis-chapter",false)
      let chapter()=context{if started.get(){next()};started.update(true)}
      let contents(c)=for x in seq(c){if major(x){chapter()};x}
      for (k,title) in (("introduction",[Introduction]),("body",[Introduction]),("conclusion",[Conclusion])){
        if has(k){
          if not seq(slot(k)).any(major) and (k!="body" or not has("introduction")){chapter();heading(level:1,title)}
          contents(slot(k))
        }
      }
      if has("bibliography"){
        next()
        {
          show heading.where(level:1):it=>block(sticky:true,width:100%,above:0pt,below:15.6pt,align(center,it.body))
          front([Bibliography])
          render-bib(slot("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
        }
      }
      if has("appendix"){
        next()
        started.update(false)
        counter(heading).update(0)
        let count=seq(slot("appendix")).filter(major).len()
        set heading(numbering:if count>1{"A.1"}else{none})
        show heading.where(level:1):set heading(numbering:if count>1{"A"}else{none},supplement:[Appendix])
        show heading.where(level:1):it=>block(sticky:true,width:100%,above:0pt,below:15.6pt,align(center,[Appendix#if count>1{[ #context counter(heading).display("A")]}: #it.body]))
        if count==0{heading(level:1)[Supplementary material]}
        contents(slot("appendix"))
      }
      if has("original-composition"){
        next()
        slot("original-composition")
      }
    }
  }
}
