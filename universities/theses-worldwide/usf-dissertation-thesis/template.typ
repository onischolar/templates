#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")={let a=meta.at(k,default:d);if a==none or a==""{d}else{a}}
  let blind=meta.at("is_blind",default:false)
  let names=if blind {()} else {g("authors",d:()).map(x=>x.name)}
  let person=names.join(", ")
  let private(k)=if blind {""} else {g(k)}
  let doctoral=g("degree_kind",d:"doctoral")=="doctoral"
  let degree=g("degree_name",d:if doctoral {"Doctor of Philosophy"} else {"Master of Science"})
  let chapter-wise=g("numbering_mode",d:"continuous")=="chapter"
  let numbered-chapter=counter("usf-chapter")
  let segment=state("usf-segment","1")
  let members=if blind {()} else {g("committee").split("\n").filter(x=>x!="")}
  let next()=pagebreak(weak:true)
  let noindent(c)={set par(first-line-indent:0pt);c}
  let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt);c}
  let head(c,listed:true)=align(center,heading(c,level:1,numbering:none,outlined:listed,bookmarked:listed))
  let part(c,b,listed:true)={next();head(c,listed:listed);b}
  let c-line(c)=block(width:100%,above:0pt,below:0pt,align(center,noindent(c)))
  let plain(c)={
    if c.has("text") {c.text}
    else if c.has("children") {c.children.map(plain).join("")}
    else if c.has("body") {plain(c.body)}
    else {""}
  }
  let first-sentence(c)={
    let t=plain(c)
    let stop=t.match(regex("[.!?] +[A-Z]"))
    if stop==none {c} else {t.slice(0,stop.start+1)}
  }
  let figure-number(f,at)={
    let n=f.caption.counter.at(at).first()
    if chapter-wise {[#segment.at(at).#n]} else {str(n)}
  }
  set document(title:meta.title,author:names)
  set text(font:latin-serif+zh-serif,lang:"en",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:36pt,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set page(paper:"us-letter",margin:1in,header:none,footer:none,number-align:center+bottom)
  show link: set text(fill:black)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3): set text(style:"italic")
  set table(align:left+top)
  show table.cell: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show footnote.entry: it=>single(it)
  set figure(gap:10pt,numbering:n=>if chapter-wise {[#segment.get().#n]} else {str(n)})
  set figure.caption(separator:[. ])
  show figure.caption: it=>align(left,single(it))
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption.where(position:top): it=>block(width:100%,above:0pt,below:0pt,sticky:true,align(left,single(it)))
  show figure.where(kind:table): f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header {f}
    else {
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let full=if equal {468pt} else {measure(t,width:468pt).width}
      let header-columns=if equal {range(n).map(_=>1fr)} else {t.columns}
      // Measure the tallest header content with the same column widths and cell insets.
      let header-cells=hd.children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
        let c=x.fields()
        let b=if x.func()==table.cell {c.at("body",default:[])} else {x}
        grid.cell(colspan:c.at("colspan",default:1),single(b))
      })
      let header-height=measure(grid(columns:header-columns,inset:(x:0.7em,y:0pt),..header-cells),width:full).height
      set table(stroke:none)
      show table.cell: cell=>context {
        let head=cell.y==0
        let continued=head and here().page()>f.location().page()
        let caption=if continued {
          block(width:full,above:0pt,below:0pt,single([Table #figure-number(f,f.location()). Continued.]))
        } else {[]}
        let pad-height=if continued {measure(caption,width:full).height+10pt} else {0pt}
        block(width:if equal {full*cell.colspan/n} else {auto},above:0pt,below:0pt,{
          if head and cell.x==0 {
            if continued {place(top+left,pdf.artifact(caption))}
            place(top+left,dy:pad-height,line(length:full,stroke:0.9pt))
            place(top+left,dy:pad-height+header-height+8.4pt,line(length:full,stroke:0.5pt))
          }
          if continued {v(pad-height,weak:false)}
          single(cell)
        })
      }
      f
    }
  }
  show figure.where(kind:image): f=>context{
    if f.placement==none {block(above:15.6pt,below:15.6pt,f)} else {f}
  }

  // The title page starts two inches below the top edge and is unnumbered.
  v(68.2pt)
  c-line(meta.title)
  v(43.2pt)
  c-line([by])
  v(43.2pt)
  c-line(if person in (none, "") {box(height:12pt)} else {person})
  v(57pt)
  c-line(single({
    [A #if doctoral { "dissertation" } else { "thesis" } submitted in partial fulfillment]
    linebreak()
    [of the requirements for the degree of]
    for field in (degree,g("department"),g("college"),"University of South Florida") {
      linebreak()
      if field=="" {box(width:0pt,height:12pt)} else {field}
    }
  }))
  v(43.2pt)
  c-line(single({
    [Major Professor: #private("major_professor")]
    for m in members {linebreak();m}
  }))
  v(29.4pt)
  c-line(single([Date of Approval:\ #private("approval_date")]))
  v(43.2pt)
  c-line([Keywords: #g("keywords")])
  v(15.6pt)
  let year=g("copyright_year")
  if blind or person in (none, "") {c-line([Copyright © #year])}
  else {c-line([Copyright © #year, #person])}
  if not blind and s("dedication")!=[] {
    part([Dedication],if g("dedication_alignment")=="center" {align(center,noindent(s("dedication")))} else {s("dedication")},listed:false)
  }
  if not blind and s("acknowledgements")!=[] {part([Acknowledgments],s("acknowledgements"),listed:false)}

  let about=if not blind {if s("about-author")!=[] {s("about-author")} else {s("biography")}} else {[]}
  let outline-lines(target,kind:none)=single({
    show outline.entry: it=>{
      let dest=it.element.location()
      let body=if kind==none {it.body()} else {first-sentence(it.body())}
      let prefix=if kind==none {it.prefix()} else {box(width:64pt,[#kind #figure-number(it.element,dest).])}
      let last=kind==none and plain(it.body())=="About the Author"
      let end=if last {[End Page]} else {it.page()}
      let dots=repeat([.],gap:2.8pt,justify:false)
      let item=it.indented(prefix,[#body #box(width:1fr,dots) #end])
      context {
        let entries=query(target).filter(x=>x.outlined)
        let first=entries.first(default:none)
        let gap=if (kind!=none or it.level==1) and first!=none and first.location()!=dest {13.8pt} else {0pt}
        pad(top:gap,link(dest,item))
      }
    }
    outline(title:none,target:target,depth:if kind==none {3} else {none},indent:36pt)
  })
  next()
  set page(numbering:"i",footer:auto,footer-descent:22pt)
  counter(page).update(1)
  head([Table of Contents],listed:false)
  outline-lines(heading)
  context {
    for (k,n,label) in ((table,"Table",[List of Tables]),(image,"Figure",[List of Figures])) {
      let target=figure.where(kind:k)
      if query(target).any(x=>x.outlined) {part(label,outline-lines(target,kind:n))}
    }
  }
  let abbr=g("abbreviation_rows").split("\n").map(x=>x.split(regex(" *\| *"))).filter(x=>x.len()>=2)
  if abbr.len()>0 or s("abbreviations")!=[] {
    part([List of Abbreviations],{
      if abbr.len()>0 {
        set table(stroke:none,inset:(_,y)=>(
          top: if y == 0 { 0pt }
            else if y == 1 { 15.6pt }
            else { 1.8pt },
          bottom:if y==abbr.len() {3pt} else {0pt},
          left:0pt,right:0pt))
        show table.cell: set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
        table(columns:(108pt,1fr),align:left+top,
          table.header([*Abbreviations*],[*Definitions*]),
          ..abbr.map(x=>(x.first(),x.slice(1).join(" | "))).flatten())
      }
      s("abbreviations")
    })
  }
  part([Abstract],s("abstract"))
  next()
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  let reset-figures()={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
  }
  {
    set heading(numbering:none)
    show heading.where(level:1): set heading(numbering:n=>[Chapter #n:])
    show heading.where(level:1): h=>{
      next()
      numbered-chapter.step()
      context{
        segment.update(str(numbered-chapter.get().first()))
        if chapter-wise {reset-figures()}
      }
      align(center,h)
    }
    s("body")
  }
  let bibliography=slots.at("bib_entries",default:())
  if bibliography.len()>0 or s("bibliography") not in (none,[],[ ]) {
    part([References],{
      render-bib(slots.at("bib_manual",default:none),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
      for e in bibliography {
        block(breakable:false,above:15.6pt,below:15.6pt,
          oni-bib-default(mode:if e.label==none {"hanging"} else {"grid"},
            entries:(e,),leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt))
      }
    })
  }
  let appendices=counter("usf-appendix")
  for k in ("appendix","appendix-b","appendix-c") {
    if s(k)!=[] {
      next()
      appendices.step()
      context{
        let letter=numbering("A",appendices.get().first())
        segment.update(letter)
        if chapter-wise {reset-figures()}
        let supplied=g(k.replace("-","_")+"_title")
        head([Appendix #letter#if supplied!="" [: #supplied]])
        s(k)
      }
    }
  }
  if about!=[] {
    next()
    set page(footer:none,numbering:none)
    head([About the Author])
    about
  }
}
