#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults
  let g(k, d:"")={
    let v=meta.at(k, default:d)
    if v in (none,"") {d} else {v}
  }
  let s(k)=slots.at(k, default:[])
  let blind=g("is_blind",d:false)
  let names=if blind {()} else {g("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let name=names.join(", ")
  let title=g("title")
  let degree=g("degree",d:"Doctor of Philosophy")
  let date=upper(g("submission_date"))
  let rights=g("copyright_year")
  let faculty=if blind {()} else {g("committee").split("\n").map(str.trim).filter(x=>x!="").map(x=>x.split("|").map(str.trim))}
  let en=latin-serif+zh-serif
  let leading=if g("line_spacing")=="one-half" {8.7pt} else {15.6pt}
  let margin=(left:1.5in,right:1in,top:1in,bottom:1in)
  let flip()=pagebreak(weak:true)
  let noindent(c)={set par(first-line-indent:0pt);c}
  let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt);c}
  let centered(c)=align(center,noindent(c))
  let h1(t,listed:false)=heading(t,level:1,numbering:none,outlined:listed,bookmarked:true)
  let coverline(t,bold:false)=block(width:100%,above:0pt,below:0pt,align(center,{
    set par(first-line-indent:0pt,leading:2.14pt,spacing:0pt)
    text(size:14pt,weight:if bold {"bold"} else {"regular"},t)
  }))
  set document(title:title,author:names)
  set text(font:en,lang:"en",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:36pt,all:true),leading:leading,spacing:leading,justify:false)
  set heading(numbering:"1.1")
  show heading: set par(first-line-indent:0pt)
  show heading: set text(size:12pt)
  show heading: set block(above:leading,below:leading,sticky:true)
  show link: set text(fill:black)
  show list: it=>noindent(it)
  show enum: it=>noindent(it)
  show footnote.entry: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show quote.where(block:true): set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set table(align:left+top)
  show table.cell: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure.where(kind:table): set figure.caption(position:top)

  set figure(gap:12pt)
  set page(paper:"us-letter",margin:(left:90pt,right:90pt,top:72pt,bottom:78.84pt),numbering:"i",header:none,footer:none)
  // Standalone unsigned draft, not the signed Adobe Sign replacement.
  let title-panel={
    set par(spacing:0pt)
    v(17.32pt)
    coverline([RICE UNIVERSITY])
    v(18.34pt)
    coverline(title,bold:true)
    v(17.98pt)
    coverline([by])
    v(18.40pt)
    coverline(name,bold:true)
    v(17.98pt)
    coverline([A THESIS SUBMITTED\ IN PARTIAL FULFILLMENT OF THE\ REQUIREMENTS FOR THE DEGREE])
    v(18.34pt)
    coverline(degree,bold:true)
    v(29.64pt)
  }
  title-panel
  context {
    let title-height=measure(block(width:432pt,above:0pt,below:0pt,title-panel)).height
    let entries=faculty.map(entry=>block(width:180pt,above:0pt,below:0pt,
      single(entry.join(linebreak()))))
    let entry-height=entries.map(x=>measure(x,width:180pt).height).sum(default:0pt)
    let room=609pt - title-height - 12pt - entry-height
    let gap=if entries.len()==0 {0pt} else {calc.max(0pt,calc.min(43.02pt,room / entries.len()))}
    align(right,block(width:180pt,above:0pt,below:0pt,{
      set align(left)
      set par(spacing:0pt,first-line-indent:0pt)
      block(width:100%,above:0pt,below:0pt,single(smallcaps([Approved, thesis committee:])))
      for entry in entries {
        v(gap)
        block(width:100%,height:0pt,above:0pt,below:0pt,place(top+left,line(length:100%,stroke:0.6pt)))
        v(0.20pt)
        entry
      }
    }))
  }
  v(1fr)
  centered(single([#smallcaps([Houston, Texas])#if date!="" [\ #date]]))
  flip()
  if rights!="" {
    set page(margin:margin)
    v(1fr)
    centered(single([Copyright © #rights #name]))
    v(1fr)
    flip()
  }
  set page(margin:margin)
  let abstract-line(c)=block(width:100%,above:0pt,below:0pt,align(center,move(dx:-18pt,noindent(c))))
  {
    set par(spacing:0pt)
    v(19.74pt)
    {show heading: set block(above:0pt,below:0pt); abstract-line(h1([ABSTRACT]))}
    v(29.4pt)
    abstract-line(title)
    v(29.4pt)
    abstract-line([by])
    v(29.4pt)
    abstract-line(name)
    v(leading)
  }
  s("abstract")
  flip()
  // Count from the title but hide the first page of each preliminary section.
  let first-front()=[#metadata("rice-front-start") <rice-front-start>]
  let front(t,c)={first-front();centered(h1(t));c;flip()}
  set page(header:context{
    let starts=query(<rice-front-start>).map(m=>m.location().page())
    if not starts.contains(here().page()) {align(right,numbering("i",counter(page).get().first()))}
  },header-ascent:18pt)
  if not blind and s("acknowledgements")!=[] {front([Acknowledgments],s("acknowledgements"))}
  context if query(heading).any(x=>x.outlined and x.level<=3) {front([Table of Contents],noindent(outline(title:none,depth:3,indent:18pt)))}
  context {
    let figures=figure.where(kind:image)
    let tables=figure.where(kind:table)
    if query(figures).any(x=>x.outlined) {front([List of Figures],noindent(outline(title:none,target:figures)))}
    if query(tables).any(x=>x.outlined) {front([List of Tables],noindent(outline(title:none,target:tables)))}
  }
  if s("preface")!=[] {front([Preface],s("preface"))}
  set page(numbering:"1",header:context align(right,str(counter(page).get().first())),header-ascent:18pt)
  counter(page).update(1)
  {
    show heading.where(level:1): it=>{flip();it}
    s("body")
  }
  let final(t,c)={flip();centered(h1(t,listed:true));c}
  if s("endnotes")!=[] {final([Notes],single(s("endnotes")))}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    final([Bibliography],noindent(render-bib(s("bibliography"),leading:1.8pt,entry-spacing:15.6pt)))
  }
  if s("appendix")!=[] {
    flip()
    counter(heading).update(0)
    let app-num(..n)={
          let ns=n.pos()
          if ns.len()==1 {[Appendix #numbering("A",ns.first())]} else {numbering("A.1",..ns)}
        }
        set heading(numbering:app-num,supplement:[Appendix])
    let appendix=s("appendix")
    if not appendix.fields().at("children",default:(appendix,)).any(x=>x.func()==heading and x.depth==1) {centered(h1([Appendix],listed:true))}
    appendix
  }
}
