#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let g(k,d:"")={let a=meta.at(k,default:d);if a==none or a=="" {d} else {a}}
  let s(k)=slots.at(k,default:[])
  let title=g("title")
  let blind=g("is_blind",d:false)
  let names=if blind {()} else {g("authors",d:()).map(x=>x.name)}
  let name=names.join(", ")
  let phd=g("degree_type",d:"doctoral")=="doctoral"
  let kind=if phd {"Dissertation"} else {"Thesis"}
  let degree=g("degree_name",d:if phd {"Doctor of Philosophy"} else {"Master of Science"})
  let split(x)=x.split("\n").filter(y=>y!="")
  let next()=pagebreak(weak:true)
  let head(c,gap:15.3pt)=block(width:100%,above:0pt,below:gap,sticky:true,align(center,heading(c,level:1,numbering:none)))
  let part(c,b,gap:15.3pt)={next();head(c,gap:gap);b}
  let chapter=state("uaf-monograph-chapter","1")
  let appendix=counter("uaf-monograph-appendix")
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let number(f,loc)=[#chapter.at(loc).#f.caption.counter.at(loc).first()]
  set document(title:title,author:names)
  set page(paper:"us-letter",margin:1in,header:none,footer:none,number-align:center+bottom)
  set text(font:latin-serif+zh-serif,lang:"en",region:"US",size:12pt,fill:black,top-edge:11.3pt,bottom-edge:0.7pt)
  set par(first-line-indent:0pt,leading:9.4pt,spacing:9.4pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:9.4pt,below:9.4pt,sticky:true)
  // These explicit additional spaces are from the current Word heading styles.
  show heading.where(level:1): set block(below:15.3pt)
  show heading.where(level:2): set block(above:21.6pt,below:15.3pt)
  show heading.where(level:3): set block(above:17.5pt,below:13.2pt)
  show heading.where(level:4): set block(above:13.4pt,below:11.5pt)
  show heading.where(level:5): set block(above:13.4pt,below:11.5pt)
  show heading.where(level:6): set block(above:11.4pt,below:9.4pt)
  show link: set text(fill:black)
  set table(align:left+top)
  show table.cell: set par(first-line-indent:0pt,leading:9.4pt,spacing:9.4pt)
  set figure(numbering:n=>[#chapter.get().#n],gap:8pt)
  set figure.caption(separator:[. ])
  show figure.caption: set text(size:11pt,top-edge:10.3pt,bottom-edge:0.7pt)
  show figure.caption: set par(first-line-indent:0pt,leading:1.7pt,spacing:1.7pt)
  show figure.caption: it=>block(width:100%,align(left,it))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top): it=>block(width:100%,above:0pt,below:0pt,sticky:true,align(left,it))
  show figure.where(kind:table): f=>context {
    let w=page.width - 144pt
    let cap=if f.caption==none {0pt} else {measure(f.caption.body,width:w).height+8pt}
    let tall=measure(f.body,width:w).height+cap > page.height - 144pt
    set block(breakable:tall)
    f
  }
  show figure.where(kind:image): it=>context {
    if it.placement==none {block(above:9.4pt,below:9.4pt,it)} else {it}
  }
  set math.equation(numbering:n=>[(Eq. #chapter.get().#n)],supplement:[Equation])
  show ref: r=>context {
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none {
      let loc=e.location()
      link(loc,[Eq. #chapter.at(loc).#counter(math.equation).at(loc).first()])
    } else {r}
  }

  let cover-row(c)=block(width:100%,above:0pt,below:0pt,c)
  let cover-lines(..a)=stack(dir:ttb,spacing:9.4pt,..a)
  let cover-group(..a)=cover-row(align(center,cover-lines(..a)))
  let filled(c)=if c=="" {box(height:12pt)} else {c}
  let position(n,role,unit:"")=if n!="" {(cover-row([#n, #role]),..if unit!="" {(cover-row(pad(left:21.6pt,unit)),)} else {()})} else {()}
  let approval=if blind {()} else {
    (
      position(g("committee_chair"),"Committee Chair")
      + split(g("committee")).map(c=>cover-row([#c, Committee Member]))
      + position(g("department_chair"),"Chair",unit:g("department"))
      + position(g("dean"),"Dean",unit:g("college"))
      + position(g("graduate_director"),"Director",unit:"Graduate School")
    )
  }
  let groups=(
    cover-group(title),
    cover-group([by],filled(name),..if blind {()} else {split(g("prior_degrees"))}),
    cover-group([A #kind Submitted in Partial Fulfillment of the Requirements],[for the Degree of]),
    cover-group(degree,[in],filled(g("program"))),
    cover-group([University of Alaska Fairbanks],filled(g("graduation_date"))),
  )+if approval.len()>0 {(cover-group([Approved:]),)} else {()}
  let approvers=pad(left:230.5pt,cover-lines(..approval))
  context {
    let used=groups.map(x=>measure(x,width:468pt).height).sum()
    let rest=if approval.len()>0 {measure(approvers,width:468pt).height+9.4pt}else{0pt}
    let spacing=calc.max(0pt,calc.min(30.1pt,(648pt - used - rest)/(groups.len()-1)))
    for (i,a) in groups.enumerate(){if i>0 {v(spacing)};a}
    if approval.len()>0 {v(9.4pt);approvers}
  }

  next()
  set page(numbering:"i",footer:auto,footer-descent:8.4pt)
  counter(page).update(2)
  head([Copyright],gap:0pt)
  v(187.7pt)
  cover-group(if blind {[© Copyright]} else {[© Copyright by #name]})
  v(17.3pt)
  cover-group([All Rights Reserved])
  if not blind and s("dedication")!=[] {part([Dedication],s("dedication"))}
  part([Abstract],s("abstract"))
  if s("plain-word-summary")!=[] {part([Plain Word Summary],s("plain-word-summary"))}
  if not blind and s("acknowledgements")!=[] {part([Acknowledgements],s("acknowledgements"))}
  if s("ai-declaration")!=[] {part([Declaration of Generative AI Assistance],s("ai-declaration"))}

  let outline-list(target,kind:none)={
    set par(first-line-indent:0pt,leading:9.4pt,spacing:9.4pt)
    show outline.entry: item=>{
      let loc=item.element.location()
      let prefix=if kind==none {item.prefix()} else {[#kind #number(item.element,loc).]}
      let dots=repeat([.],gap:2.8pt,justify:false)
      link(loc,item.indented(prefix,[#item.body() #box(width:18pt,dots)#box(width:1fr,dots) #item.page()]))
    }
    let ind(l)=if kind==none {(0pt,21.6pt,25.92pt,30.24pt).at(l,default:30.24pt)} else {0pt}
    outline(title:none,target:target,depth:if kind==none {4} else {none},indent:ind)
  }
  part([Table of Contents],outline-list(heading))
  context {
    for (k,n,h) in ((image,"Figure",[List of Figures]),(table,"Table",[List of Tables])) {
      let target=figure.where(kind:k)
      if query(target).any(x=>x.outlined) {part(h,outline-list(target,kind:n))}
    }
  }

  next()
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  {
    set par(first-line-indent:(amount:21.6pt,all:true))
    set heading(numbering:(..a)=>{
      let v=a.pos()
      if v.len()==1 {[Chapter #v.first():]} else {numbering("1.1",..v)}
    })
    show heading.where(level:1): h=>{
      next()
      context {
        chapter.update(str(counter(heading).at(h.location()).first()))
        reset()
      }
      align(center,h)
    }
    s("body")
  }

  if s("landscape")!=[] {
    next()
    {
      set page(paper:"us-letter",flipped:true,margin:1in)
      s("landscape")
      next()
    }
  }
  if s("bibliography")!=none and s("bibliography")!=[] {
    part([References],render-bib(s("bibliography"),size:12pt,leading:9.4pt,entry-spacing:17.4pt,hanging-indent:0pt),gap:38.2pt)
  }
  for k in ("appendix","appendix-b","appendix-c") {
    if s(k)!=[] {
      next()
      appendix.step()
      context {
        let letter=numbering("A",appendix.get().first())
        chapter.update(letter)
        reset()
        head([Appendix #letter])
        set par(first-line-indent:(amount:21.6pt,all:true))
        set heading(numbering:(..a)=>{
          let vs=a.pos().slice(1)
          if vs.len()==0 {[]} else {[#letter.#numbering("1.1",..vs).]}
        })
        s(k)
      }
    }
  }
}
