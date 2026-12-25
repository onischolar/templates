#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:center,continued:(p,last)=>if p>0{
    block(width:100%,inset:(bottom:12pt),align(center,[Table #counter(figure.where(kind:table)).display() (continued)]))
  })
  let has(x)=x not in ("",none,[],[ ])
  let get(k,default:"")={
    let x=meta.at(k,default:default)
    if has(x){x}else{default}
  }
  let src(k)=slots.at(k,default:[])
  let present(k)=has(src(k))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let major(c)=c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1))
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let doctor=get("degree_type",default:"doctoral")=="doctoral"
  let degree=get("degree",default:if doctor{"Doctor of Philosophy"}else{"Master of Science"})
  let year=get("year")
  let b=src("bibliography")
  let bib=has(b) or slots.at("bib_manual",default:none)!=none or slots.at("bib_entries",default:()).len()>0
  let fields=("dedication","acknowledgements","abstract","preface","symbols","abbreviations","introduction","body","conclusion","endnotes","appendix")
  let full=fields.any(present) or bib
  let body-exists=("introduction","body","conclusion","endnotes","appendix").any(present) or bib
  let single=1.8pt
  let leading=15.6pt
  let margins=(left:1.25in,right:1.25in,top:1in,bottom:1in)
  let jump()=pagebreak(weak:true)
  let folio(f)=context align(center,counter(page).display(f))
  let chapter-number(..n)={
    let a=n.pos()
    if a.len()==1{[Chapter #numbering("1",a.first()):]}else{numbering("1.1",..a)}
  }
  let appendix-number(..n)={
    let a=n.pos()
    if a.len()==1{[Appendix #numbering("A",a.first()):]}else{numbering("A.1",..a)}
  }
  set document(title:meta.title,author:names,keywords:meta.at("keywords",default:()))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,fill:black,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
  align(center+horizon,{
    set par(leading:single,spacing:single,first-line-indent:0pt)
    let linepart(c)=block(width:100%,above:0pt,below:0pt,c)
    if has(meta.title){linepart(upper(meta.title))}
    if has(author){v(15.6pt);linepart([By]);v(15.6pt);linepart(author)}
    if named and has(get("prior_degrees")){
      v(15.6pt)
      for d in get("prior_degrees").split(";"){
        for part in d.split("|"){linepart(part)}
        v(15.6pt)
      }
    }else{v(15.6pt)}
    line(length:50%,stroke:.5pt+black)
    v(15.6pt)
    for c in ([Submitted in Partial Fulfillment of the Requirements],[For the Degree of #degree#if has(get("major")){[ in]}],get("major"),get("college"),[University of South Carolina],year){
      if has(c){linepart(c);v(15.6pt)}
    }
    if named{
      let advisor=get("advisor")
      let members=get("members")
      if has(advisor) or has(members) or has(get("dean")){
        linepart([Accepted by:])
        v(15.6pt)
      }
      if has(advisor){
        for a in advisor.split(";"){
          linepart([#a, #if doctor{[Major Professor]}else{[Director of Thesis]}])
          v(15.6pt)
        }
      }
      if has(members){
        for a in members.split(";"){
          linepart([#a, #if doctor{[Committee Member]}else{[Reader]}])
          v(15.6pt)
        }
      }
      if has(get("dean")){linepart([#get("dean"), Dean of the Graduate School])}
    }
  })
  if full{
    set page(numbering:"i",header:none,footer:folio("i"),footer-descent:18pt)
    jump()
    counter(page).update(2)
    if named and get("copyright",default:"yes")=="yes"{
      align(center+bottom,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        if has(author){[© Copyright by #author#if has(year){[, #year]}];parbreak()}
        [#get("license",default:"All Rights Reserved.")]
        v(72pt)
      })
      jump()
    }
    let title(c,listed:true)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,c)
    show heading:set text(weight:"bold",size:12pt)
    show heading:it=>block(width:100%,above:if it.level==1{0pt}else{leading},below:leading,sticky:true,{
      set par(leading:single,spacing:single,first-line-indent:0pt)
      align(if it.level==1{center}else{left},it)
    })
    let start(c,listed:true)={v(72pt,weak:false);title(c,listed:listed);v(13.8pt)}
    let front(k,c)=if present(k){start(c);src(k);jump()}
    if named{
      front("dedication",[Dedication])
      front("acknowledgements",[Acknowledgements])
    }
    front("abstract",[Abstract])
    front("preface",[Preface])
    let contents(sel,depth:2)={
      set par(leading:single,spacing:single,first-line-indent:0pt)
      show outline.entry:set block(above:leading)
      outline(title:none,target:sel,depth:depth,indent:24pt)
    }
    if body-exists or present("abstract"){
      start([Table of Contents],listed:false)
      contents(heading.where(outlined:true))
      jump()
    }
    let figures(c,sel)=context if query(sel).len()>0{
      start(c)
      contents(sel)
      jump()
    }
    figures([List of Tables],figure.where(kind:table,outlined:true))
    figures([List of Figures],figure.where(kind:image,outlined:true))
    front("symbols",[List of Symbols])
    front("abbreviations",[List of Abbreviations])
    if body-exists{
      set page(numbering:"1",header:none,footer:folio("1"),footer-descent:18pt)
      jump()
      counter(page).update(1)
      set heading(numbering:chapter-number,supplement:[Section])
      show heading.where(level:1):set heading(supplement:[Chapter])
      show heading.where(level:1):it=>block(width:100%,above:0pt,below:leading,sticky:true,align(center,{
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      set table(align:left+top)
      show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
      set figure(gap:15.6pt)
      set figure.caption(separator:[ ])
      show figure:set block(above:leading,below:leading)
      show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,{
        set text(size:12pt,weight:"regular")
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }))
      show footnote.entry:it=>{
        set text(size:10pt)
        set par(leading:single,spacing:single,first-line-indent:0pt)
        it
      }
      let reset()={
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
      }
      let chapters(c)=for x in seq(c){
        if major(x){
          jump()
          reset()
          v(72pt,weak:false)
        }
        x
      }
      set figure(numbering:n=>[#calc.max(1,counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#calc.max(1,counter(heading).get().first()).#n)])
      counter(heading).update(0)
      if present("introduction"){
        if not seq(src("introduction")).any(major){
          chapters(heading(level:1)[Introduction])
          src("introduction")
        }else{chapters(src("introduction"))}
      }
      if present("body"){chapters(src("body"))}
      if present("conclusion"){
        if not seq(src("conclusion")).any(major){
          chapters(heading(level:1)[Conclusion])
          src("conclusion")
        }else{chapters(src("conclusion"))}
      }
      if present("endnotes"){jump();start([Endnotes]);src("endnotes")}
      if bib{
        jump()
        start([References])
        render-bib(b,size:12pt,leading:single,entry-spacing:leading,hanging-indent:36pt)
      }
      if present("appendix"){
        jump()
        counter(heading).update(0)
        set heading(numbering:appendix-number,supplement:[Appendix])
        show heading.where(level:1):set heading(supplement:[Appendix])
        show heading.where(level:2):set heading(supplement:[Section])
        set figure(numbering:n=>[#numbering("A",calc.max(1,counter(heading).get().first())).#n])
        set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first())).#n)])
        if not seq(src("appendix")).any(major){
          chapters(heading(level:1)[Supplementary Material])
          src("appendix")
        }else{chapters(src("appendix"))}
      }
    }
  }
}
