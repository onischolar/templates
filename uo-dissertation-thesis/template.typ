#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = { let v=meta.at(k,default:d); if v==none or v==""{d}else{v} }
  let s(k) = slots.at(k,default:[])
  let doctoral = g("degree_kind",d:"doctoral")=="doctoral"
  let kind = if doctoral {"Dissertation"} else {"Thesis"}
  let degree = g("degree_name",d:if doctoral {"Doctor of Philosophy"} else {"Master of Science"})
  let major = g("major")
  let term = g("graduation_term")
  let from-term=term.match(regex("\\d{4}"))
  let year = g("copyright_year",d:if from-term==none {""} else {from-term.text})
  let blind = meta.at("is_blind",default:false)
  let names = if blind {()} else {meta.at("authors",default:()).map(x=>x.name)}
  let person=names.join(", ")
  let lead=if g("line_spacing",d:"double")=="one_and_half"{8.7pt}else{15.6pt}
  let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt); c}
  let noindent(c)={set par(first-line-indent:0pt);c}
  let heads(body,listed:false)=heading(level:1,numbering:none,outlined:listed,bookmarked:true,body)
  let new()=pagebreak(weak:true)
  let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,noindent(c)))
  let section-heading(t,listed:false,gap:lead)={
    block(width:100%,above:0pt,below:gap,sticky:true,align(center,noindent(heads(t,listed:listed))))
  }
  let opt(t,c)={if c!=[]{new();section-heading(t);c}}
  let entries(k)=g(k).split("\n").map(str.trim).filter(x=>x!="")
  let roles = if doctoral {
    (("advisor","Advisor"),("co_advisor","Co-Advisor"),("chair","Chair"),("core_members","Core Member"),("institutional_representative","Institutional Representative"))
  } else {
    (if g("advisor")!="" {("advisor","Advisor")} else {("chair","Chair")},("members","Member"))
  }
  let committee=if blind {()} else {roles.map(((k,r))=>entries(k).map(n=>[#n, #r])).flatten()}
  set document(title:meta.title,author:names)
  set text(font:latin-serif+zh-serif,lang:"en",region:"US",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set page(paper:"us-letter",margin:1in,header:none,numbering:"1",number-align:center+bottom,footer:none)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:0.5in,all:true),justify:false)
  show heading: set text(size:12pt,weight:"regular")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:lead,below:lead,sticky:true)
  show link: set text(fill:black)
  show footnote.entry: it=>single(text(size:10pt,it))
  set footnote.entry(gap:12pt)
  show quote.where(block:true): it=>block(inset:(left:36pt),single(it.body))
  set table(align:left+top)
  show table.cell: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set figure(gap:8pt)
  show figure.caption: it=>block(width:100%,above:0pt,below:0pt,align(left,single(it)))
  show figure.caption.where(position:top): it=>block(width:100%,above:0pt,below:0pt,sticky:true,align(left,single(it)))
  set figure.caption(separator:[. ])
  show figure.caption: set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): f => context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header { f }
    else {
      let n=t.columns.len()
      let equal=t.columns.all(x=>x==auto)
      let table-width=if equal {468pt} else {measure(t,width:468pt).width}
      let header-cols=if equal {range(n).map(_=>1fr)} else {t.columns}
      let header-cells=hd.children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
        let c=x.fields()
        let b=if x.func()==table.cell {c.at("body",default:[])} else {x}
        grid.cell(colspan:c.at("colspan",default:1),single(b))
      })
      let header-height=measure(grid(columns:header-cols,inset:(x:0.7em,y:0pt),..header-cells),width:table-width).height
      set table(stroke:none)
      show table.cell: cell => context {
        let head=cell.y==0
        let continued=head and here().page()>f.location().page()
        let caption=if continued {
          let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
          block(width:table-width,above:0pt,below:0pt,single([Table #num. (continued).]))
        } else {[]}
        let gap=if continued {measure(caption,width:table-width).height+8pt} else {0pt}
        block(width:if equal {table-width * cell.colspan / n} else {auto},above:0pt,below:0pt,{
          if head and cell.x==0 {
            if continued {place(top+left,pdf.artifact(caption))}
            place(top+left,dy:gap,line(length:table-width,stroke:0.9pt))
            place(top+left,dy:gap+header-height+8.4pt,line(length:table-width,stroke:0.5pt))
          }
          if continued {v(gap,weak:false)}
          single(cell)
        })
      }
      f
    }
  }
  show figure.where(kind:image): it=>context {
    if it.placement==none {block(breakable:false,above:15.6pt,below:15.6pt,it)} else {it}
  }

  // The two current Word covers use different vertical placement, not different page structure.
  let top-cover={
    set par(first-line-indent:0pt,leading:15.6pt,spacing:0pt)
    if not doctoral {v(54.4pt)}
    centerline(meta.title)
    v(if doctoral {29.6pt} else {70.8pt})
    centerline([by])
    v(if doctoral {29.6pt} else {15.6pt})
    centerline(if person=="" {box(height:12pt)} else {person})
    v(if doctoral {47.7pt} else {57pt})
    let sep=if doctoral {17.85pt} else {15.6pt}
    centerline(stack(dir:ttb,spacing:sep,
      [A #lower(kind) accepted and approved in partial fulfillment of the],
      [requirements for the degree of],degree,
      if major=="" {box(height:12pt)} else {[in #major]}))
  }
  top-cover
  context {
    let top-use=measure(block(width:468pt,above:0pt,below:0pt,top-cover)).height
    let heights=committee.map(x=>measure(block(width:468pt,above:0pt,below:0pt,single(x))).height).sum(default:0pt)
    let gaps=committee.len()+1
    let natural-sep=if doctoral {17.85pt} else {15.6pt}
    let spare=648pt - top-use - heights - 36pt - 24pt
    let jump=calc.max(0pt,calc.min(if doctoral {47.7pt} else {43.2pt}, spare / 2))
    let step=calc.max(0pt,calc.min(natural-sep,(spare - jump) / gaps))
    v(jump)
    if not blind {
      centerline(single([#kind Committee:]))
      for member in committee {v(step);centerline(single(member))}
      v(if doctoral {43.9pt} else {40.1pt})
    } else {v(24pt)}
    centerline(single([University of Oregon]))
    if term!="" {v(15.6pt);centerline(single(term))}
  }

  new()
  set page(footer:auto,footer-descent:3.4pt)
  v(206.2pt)
  centerline(single({
    [© #year #person]
    let cc=g("cc_license");let url=g("cc_url")
    if cc!="" and (url.starts-with("https://") or url.starts-with("http://")) {
      linebreak()
      [This work is openly licensed via #link(url,cc).]
    }
  }))
  new()
  {
    set par(spacing:0pt)
    section-heading([#upper(kind) ABSTRACT],gap:0pt)
    for field in (if person=="" {box(height:12pt)} else {person},
      if major=="" {degree} else {[#degree in #major]},[Title: #meta.title]) {
      v(15.6pt)
      block(above:0pt,below:0pt,single(field))
    }
    v(29.4pt)
  }
  s("abstract")
  s("abstract-supplement")

  let cv=(
    ("vita-schools",[GRADUATE AND UNDERGRADUATE SCHOOLS ATTENDED:]),
    ("vita-degrees",[DEGREES AWARDED:]),
    ("vita-interests",[AREAS OF SPECIAL INTEREST:]),
    ("vita-experience",[PROFESSIONAL EXPERIENCE:]),
    ("vita-awards",[GRANTS, AWARDS, AND HONORS:]),
    ("publications",[PUBLICATIONS:]),
  )
  if not blind {
    if "biography" in slots or "vita" in slots or cv.any(((k,t))=>k in slots) {
      new()
      section-heading([CURRICULUM VITAE])
      single({
        [NAME OF AUTHOR: #person]
        if "biography" in slots {s("biography")}
        if "vita" in slots {s("vita")}
        for (k,label) in cv {
          if k in slots {v(13.8pt);block(sticky:true,label);v(13.8pt);pad(left:36pt,s(k))}
        }
      })
    }
    opt([ACKNOWLEDGMENTS],s("acknowledgements"))
    opt([DEDICATION],s("dedication"))
  }
  let supplement-list=s("supplemental-files")
  let aligned-outline(target, left-label)={
    if left-label=="Chapter" {section-heading([TABLE OF CONTENTS])}
    single({
      block(width:100%,above:0pt,below:0pt,[#left-label #h(1fr) Page])
      v(13.8pt)
      show outline.entry: it => {
        let target=it.element.location()
        let prefix=if left-label=="Chapter" {it.prefix()} else {
          let numbered=numbering(it.element.numbering,..it.element.caption.counter.at(target))
          [#numbered.]
        }
        let content=if left-label=="Chapter" and it.level==1 {upper(it.body())} else {it.body()}
        let dots=repeat([.],gap:3pt,justify:false)
        pad(bottom:13.8pt,link(target,it.indented(prefix,[
          #content #box(width:18pt,dots)#box(width:1fr,dots) #it.page()
        ])))
      }
      outline(title:none,target:target,depth:if left-label=="Chapter" {5} else {none},indent:18pt)
    })
  }
  new()
  aligned-outline(heading,"Chapter")
  if supplement-list!=[] {v(12pt);single([SUPPLEMENTAL FILES]);pad(left:36pt,single(supplement-list))}
  context {
    for (k,h,label) in ((image,[LIST OF FIGURES],"Figure"),(table,[LIST OF TABLES],"Table"),("scheme",[LIST OF SCHEMES],"Scheme")) {
      let target=figure.where(kind:k)
      if query(target).any(x=>x.outlined) {
        new(); section-heading(h); aligned-outline(target,label)
      }
    }
  }
  new()
  {
    set heading(numbering:(..n)=>{
      let a=n.pos()
      if a.len()==1 {[CHAPTER #numbering("I",a.first()):]} else {numbering("1.1",..a)}
    })
    show heading.where(level:1): it=>{new();align(center,upper(it))}
    s("body")
  }
  if s("appendix")!=[] {new();section-heading([APPENDIX],listed:true);s("appendix")}
  if s("endnotes")!=[] {new();section-heading([NOTES],listed:true);single(s("endnotes"))}
  if slots.at("bib_entries",default:()).len()>0 {
    new();section-heading([REFERENCES CITED],listed:true)
    single(render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:0.5in))
  }
}
