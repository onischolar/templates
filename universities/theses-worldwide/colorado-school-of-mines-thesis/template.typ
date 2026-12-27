#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let g(k,d:"")={let a=meta.at(k,default:d);if a==none {d}else{a}}
  let s(k)=slots.at(k,default:[])
  let title=g("title")
  let doctoral=g("degree_kind",d:"masters")=="doctoral"
  let degree=if doctoral {"Doctor of Philosophy"} else {"Master of Science"}
  let blind=g("is_blind",d:false)
  let names=if blind {()} else {g("authors",d:()).map(x=>x.name)}
  let person=names.join(", ")
  let pr(k)=if blind {""} else {g(k)}
  let year=str(g("copyright_year"))
  let lead=if g("line_spacing",d:"one_and_half")=="double" {15.6pt} else {8.7pt}
  let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);c}
  let noindent(c)={set par(first-line-indent:0pt);c}
  let heads(body,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,body)
  let new()=pagebreak(weak:true)
  let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,noindent(c)))
  let section-heading(t,listed:true)=centerline(heads(t,listed:listed))
  let landscape=state("mines-landscape",false)
  let section=state("mines-section","1")
  let plain(c)={
    if c.has("text") {c.text}
    else if c.has("children") {c.children.map(plain).join("")}
    else if c.has("body") {plain(c.body)}
    else if c.func()==linebreak { " " }
    else {""}
  }
  let pyramid(c)=context {
    let words=plain(c).split(regex("\s+")).filter(w=>w!="")
    let width(line)=measure(box(line)).width
    let lines=()
    let current=""
    let limit=468pt
    for word in words {
      let next=if current=="" {word} else {current+" "+word}
      if current!="" and width(next)>limit {
        lines.push(current)
        limit=calc.max(width(word),calc.min(limit,width(current)-0.5pt))
        current=word
      } else { current=next }
    }
    if current!="" {lines.push(current)}
    if words.len()==0 {c}
    else if lines.any(l=>width(l)>468pt) {upper(c)}
    else {lines.map(l=>text(l)).join(linebreak())}
  }
  set document(title:meta.title,author:names)
  set text(font:latin-serif+zh-serif,lang:"en",region:"US",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set page(paper:"us-letter",margin:1in,header:none,numbering:none,number-align:center+bottom,footer:none)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:0.5in,all:true),justify:false)
  show heading: set text(size:12pt,weight:"regular")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(weight:"bold")
  show heading.where(level:4): set text(weight:"bold")
  show link: set text(fill:black)
  show footnote.entry: it=>single(text(size:10pt,it))
  set footnote.entry(gap:12pt)
  show quote.where(block:true): it=>block(inset:(left:36pt),single(it.body))
  set table(align:left+top)
  show table.cell: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set figure(gap:8pt)
  set figure(numbering:n=>[#section.get().#n])
  set math.equation(numbering:n=>[(#section.get().#n)],supplement:[Equation])
  set figure.caption(separator:[. ])
  show figure.caption: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption.where(position:top): it=>block(above:0pt,below:0pt,sticky:true,it)
  show figure.where(kind:table): f => context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header { f }
    else {
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let available=if landscape.get() {648pt} else {468pt}
      let table-width=if equal {available} else {measure(t,width:available).width}
      set table(stroke:(_,y)=>(bottom:if y==0 {0.5pt} else {none}))
      show table.cell: cell => context {
        let head=cell.y==0
        let continued=head and here().page()>f.location().page()
        let caption=if continued {
          let num=[#section.at(f.location()).#f.caption.counter.at(f.location()).first()]
          block(width:table-width,above:0pt,below:0pt,single([Table #num Continued]))
        } else {[]}
        let gap=if continued {measure(caption,width:table-width).height+8pt} else {0pt}
        block(width:if equal {table-width * cell.colspan / n} else {auto},above:0pt,below:0pt,{
          if head and cell.x==0 {
            if continued {place(top+left,pdf.artifact(caption))}
            place(top+left,dy:gap,line(length:table-width,stroke:0.9pt))
          }
          if continued {v(gap,weak:false)}
          single(cell)
        })
      }
      f
    }
  }
  show figure.where(kind:image): it=>context {
    if it.placement==none {block(above:15.6pt,below:15.6pt,it)} else {it}
  }

  // Preserve the exact title; measure the line widths after applying capitals.
  context {
    let headline=noindent(pyramid(upper([#title])))
    let ht=measure(block(width:468pt,above:0pt,below:0pt,headline)).height
    v(calc.max(0pt,(648pt - ht) / 2))
    centerline(headline)
  }
  v(1fr)
  centerline(noindent([by\ #person]))
  v(3.4pt)
  new()
  if not blind and year!="" {
    v(1fr)
    centerline([Copyright by #person #year\ All Rights Reserved])
    v(1fr)
    new()
  }

  set page(numbering:"i",footer:auto,footer-descent:22.4pt)
  counter(page).update(2)
  [A thesis submitted to the Faculty and the Board of Trustees of the Colorado School of Mines in partial fulfillment of the requirements for the degree of #degree#if g("major")!="" [ (#g("major"))].]
  let date-line()=block(above:0pt,below:0pt,noindent([Golden, Colorado\ Date #box(width:107pt,line(length:100%,stroke:0.5pt))]))
  let sign(name,role:none,unit:none)=block(width:100%,above:0pt,below:0pt,breakable:false,align(right,single({
    [Signed: #box(width:140pt,line(length:100%,stroke:0.5pt))]
    if name!="" {linebreak();name}
    if role!=none and role!="" {linebreak();role}
    if unit!=none and unit!="" {linebreak();unit}
  })))
  // Lines intentionally remain unsigned and undated.
  v(37pt)
  date-line()
  v(86pt)
  sign(person)
  v(57pt)
  sign(pr("advisor"),role:[Thesis Advisor])
  if pr("co_advisor")!="" {v(28pt);sign(pr("co_advisor"),role:[Thesis Co-advisor])}
  v(if pr("co_advisor")=="" {28pt} else {16pt})
  date-line()
  v(52pt)
  sign(pr("program_head"),role:pr("program_head_title"),unit:pr("department"))
  new()
  counter(page).update(3)
  v(37pt)
  section-heading([ABSTRACT])
  v(lead+17.9pt)
  s("abstract")
  s("abstract-supplement")

  let listing(target,kind:none)=single({
    show outline.entry: it=>{
      let loc=it.element.location()
      let prefix=if kind==none {it.prefix()} else {
        [#kind #section.at(loc).#it.element.caption.counter.at(loc).first()]
      }
      let lead-dots=repeat([.],gap:3pt,justify:false)
      let title=if kind==none and it.level==1 {upper(it.body())} else {it.body()}
      pad(bottom:lead - 1.8pt,link(loc,it.indented(prefix,[
        #title #box(width:18pt,lead-dots)#box(width:1fr,lead-dots) #it.page()
      ])))
    }
    outline(title:none,target:target,depth:if kind==none {4} else {none},indent:18pt)
  })
  new()
  section-heading([TABLE OF CONTENTS],listed:false)
  v(lead - 1.8pt)
  listing(heading)
  context {
    for (kind,name,h) in ((image,"Figure",[LIST OF FIGURES]),(table,"Table",[LIST OF TABLES])) {
      let target=figure.where(kind:kind)
      if query(target).any(x=>x.outlined) {
        new();section-heading(h);v(lead - 1.8pt);listing(target,kind:name)
      }
    }
  }
  for (k,label) in (("symbols",[LIST OF SYMBOLS]),("abbreviations",[LIST OF ABBREVIATIONS]),("acknowledgements",[ACKNOWLEDGMENTS]),("dedication",[DEDICATION])) {
    if s(k)!=[] and (not blind or k in ("symbols","abbreviations")) {
      new()
      if k=="dedication" {
        v(1fr)
        section-heading(label)
        v(lead)
        centerline(s(k))
        v(1fr)
      } else {
        section-heading(label)
        v(lead)
        s(k)
      }
    }
  }
  let wide(k)={
    let raw=s(k)
    if raw!=[] {
      new()
      set page(paper:"us-letter",flipped:true,margin:1in)
      landscape.update(true)
      raw
      new()
      landscape.update(false)
    }
  }
  let local-counts()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  new()
  set page(numbering:"1")
  counter(page).update(1)
  counter(heading).update(0)
  {
    set heading(numbering:(..ns)=>{
      let a=ns.pos()
      if a.len()==1 {[CHAPTER #a.first()]} else {numbering("1.1",..a)}
    })
    show heading.where(level:1): it => {
      new()
      context {
        let n=counter(heading).at(it.location()).first()
        section.update(str(n))
        local-counts()
        v(37pt)
        centerline([CHAPTER #n\ #pyramid(upper(it.body))])
      }
      v(lead)
    }
    s("body")
  }
  wide("landscape")
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    new();section-heading([REFERENCES]);v(lead)
    single(render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:lead,hanging-indent:36pt))
  }
  let appendices=state("mines-appendix-index",0)
  for k in ("appendix","appendix-b","appendix-c","appendix-d") {
    let raw=s(k)
    if raw!=[] {
      new()
      appendices.update(x=>x+1)
      context {
        let letter=numbering("A",appendices.get())
        section.update(letter)
        local-counts()
        section-heading([APPENDIX #letter])
        v(lead)
        {
          counter(heading).update(0)
          set heading(numbering:(..ns)=>[#letter.#numbering("1.1",..ns.pos())])
          raw
        }
        if k=="appendix" {wide("appendix-landscape")}
      }
    }
  }
}
