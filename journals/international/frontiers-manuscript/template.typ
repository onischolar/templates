#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  let supp=meta.at("supplementary_manuscript",default:false)
  let named=not meta.is_blind and not supp
  let authors=if named {meta.authors} else {()}
  let authors-head=if authors.len()==0 {""} else {authors.first().name.split(" ").last() + if authors.len()>1 {" et al."} else {""}}
  let running=if named {meta.at("running_head",default:"")} else {""}
  let names=authors.map(a=>a.name)
  let affiliates(a)=a.affiliation_list.map(u=>u.name).filter(x=>x!="")
  let affs=authors.map(affiliates).flatten().dedup()
  let paper-title=if supp {"Supplementary Material"} else {meta.title}
  let compact(t,w,bold:true,italic:false)=context {
    let c=t.clusters()
    let k=calc.min(c.len(),120)
    let mark(i)=text(font:latin-sans,size:11pt,weight:if bold {"bold"} else {"regular"},style:if italic {"italic"} else {"normal"},c.slice(0,i).join("") + if i < c.len() {"…"} else {""})
    while k > 0 and measure(box(mark(k))).width > w {k -= 1}
    mark(k)
  }
  set document(title:paper-title,author:names)
  set page(paper:"a4",margin:(inside:16mm,outside:17mm,top:75pt,bottom:94pt),
    foreground:context pdf.artifact({
      let n=counter(page).get().first()
      let x=if calc.odd(n) {16mm} else {17mm}
      let m=if calc.odd(n) {17mm} else {16mm}
      let w=210mm - x - m
      if n==1 {
        place(top+left,dx:x,dy:23.5pt,image("frontiers-mark.png",width:144pt))
        place(top+left,dx:x + 8.5pt,dy:if supp {71.6pt} else {86.2pt},line(length:w,stroke:1pt))
        if not supp and meta.at("line_numbers",default:true) {place(top+left,dx:x - 16pt,dy:79pt,text(font:latin-sans,size:10pt,[1]))}
      } else {
        place(top+left,dx:x,dy:41pt,block(width:w,grid(
          columns:(1fr,1fr),align:(left,right),
          compact(authors-head,w/2 - 8pt,italic:true),
          compact(running,w/2 - 8pt),
        )))
        place(top+left,dx:x,dy:59.5pt,line(length:w,stroke:.5pt))
      }
      place(top+left,dx:x,dy:776.2pt,line(length:w,stroke:if n==1 {1pt} else {.5pt}))
      place(top+left,dx:x,dy:781pt,block(width:w,grid(columns:(1fr,auto),align:(left,right),
        if n==1 or (supp and calc.even(n)) {[]} else {text(font:latin-sans,weight:"bold",size:11pt,[Frontiers])},
        text(font:latin-sans,weight:"bold",size:11pt,str(n)),
      )))
    }))
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,hyphenate:true,top-edge:.8em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:8.5pt,spacing:9pt,leading:5.4pt)
  set par.line(numbering:if supp or not meta.at("line_numbers",default:true) {none} else {n=>str(n + 1)},number-align:left,number-clearance:10pt)
  show par.line: set text(font:latin-sans,size:10pt,weight:"regular")
  show regex("\S{34,}"): token=>token.text.clusters().chunks(7).map(c=>c.join("")).join(sym.zws)
  set heading(numbering:"1.1")
  show heading: set text(font:latin-sans,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:11pt,below:8pt,sticky:true)
  show heading.where(level:1): set text(size:13pt)
  show heading.where(level:1): set par.line(numbering:none)
  show heading.where(level:1): set block(above:if supp {18pt} else {30pt},below:if supp {12pt} else {25pt})
  show heading.where(level:1): upper
  show heading.where(level:3): set text(weight:"regular")
  show heading.where(level:4): set text(style:"italic")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  set math.equation(numbering:if supp {"(S1)"} else {"(1)"})
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))}
    else if supp and e!=none and e.func()==figure and e.kind in (image,table) {
      link(e.location(),[#e.supplement #numbering("S1",..counter(figure.where(kind:e.kind)).at(e.location()))])
    } else {it}
  }
  show figure: set par.line(numbering:none)
  show figure: it=>{show regex("\\([a-z]\\)"): t=>upper(t.text); it}
  // The supplied LaTeX/PDF manuscript includes the image in place, with its
  // numbered caption and accompanying explanatory material in the final legends.
  show figure.where(kind:image): it=>context {
    let parts=oni-parts(it)
    if parts==none {it}
    else {
      let image-body=block(width:100%,align(center,parts.body))
      if it.placement==none {image-body}
      else {place(it.placement,scope:it.scope,float:true,image-body)}
      parts.footnotes
    }
  }
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure(numbering:"S1") if supp
  show figure.where(kind:table): set figure(numbering:"S1") if supp
  set figure.caption(separator:[. ])
  show figure.caption: set text(size:12pt)
  show figure.caption: set par(first-line-indent:0pt,justify:false)
  show figure.caption: it=>context {
    let prefix=if it.numbering==none {[]} else {strong([#it.supplement #it.counter.display(it.numbering). ])}
    align(left,block(sticky:it.kind == table,width:100%,[#prefix#it.body]))
  }
  set table(stroke:(_,y)=>(top:if y==0{0.5pt},bottom:if y==0{0.5pt}),inset:(x:4pt,y:3pt))
  show table: set text(size:10pt)
  show table: set par(first-line-indent:0pt,leading:3pt)
  show table: it=>align(center,block(breakable:true,stroke:(bottom:.5pt),it))

  let notenum(loc)=context str(counter(footnote).at(loc).first() - query(selector(<frontiers-inline-note>).before(loc)).len())
  show footnote: f=>context {
    let loc=f.location(); let dest=query(<frontiers-print-note>).find(a=>a.value==loc)
    if dest==none {super(notenum(loc))} else {link(dest.location(),super(notenum(loc)))}
  }
  show footnote.entry: f=>context {
    let loc=f.note.location()
    if not query(<frontiers-inline-note>).any(a=>a.value==loc) {
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:3.6pt)
      set par.line(numbering:none)
      [#metadata(loc) <frontiers-print-note>#link(loc,super(notenum(loc)))#h(.45em)#f.note.body]
    }
  }
  show raw: set text(font:mono-stack,size:10pt)
  show raw.where(block:true): oni-raw-block
  block({
    set text(font:latin-sans,size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:5.4pt)
    set par.line(numbering:none)
    v(if supp {14pt} else {25pt})
    block(sticky:authors.len()>0,text(size:20pt,weight:"bold",style:if supp {"italic"} else {"normal"},paper-title))
    if named and authors.len()>0 {
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      block(text(weight:"bold",authors.map(a=>{
        let id=affiliates(a).map(s=>str(affs.position(x=>x==s)+1)).join(",")
        let tags=if a.at("corresponding",default:false) and id!="" {id+",*"} else if a.at("corresponding",default:false) {"*"} else {id}
        let p=a.at("present_address",default:"")
        [#a.name#if tags!="" {super(tags)}#if p!="" {super("†")}]
      }).join(", ",last:" and ")))
      for (i,a) in affs.enumerate() {block(emph([#super(str(i+1))#a]))}
      if corr.len()>0 {
        block([Correspondence\*:])
        for a in corr {
          block([#a.name#if a.at("email",default:"")!="" {linebreak(); link("mailto:"+a.email,a.email)}])
        }
      }
      for a in authors {
        let place=a.at("present_address",default:"")
        if place!="" {block([† #a.name: #place])}
      }
      if "author-note" in slots {slots.at("author-note")}
    }
    if not supp {
      context {
        let w=meta.at("word_count",default:"")
        let f=query(figure.where(kind:image)).len(); let t=query(figure.where(kind:table)).len()
        if w!="" or f+t>0 {block(text(size:8pt)[#if w!="" {[Word count: #w. ]}Figures: #f. Tables: #t.])}
      }
    }
  })
  if not supp and "abstract" in slots {
    block(above:30pt,below:20pt,{
      set text(font:latin-sans,size:12pt)
      set par(first-line-indent:0pt,leading:5.4pt,justify:true)
      block(sticky:true)[*ABSTRACT*]
      set heading(numbering:none)
      show heading: set block(above:6pt,below:3pt)
      show heading: set text(size:12pt)
      slots.abstract
      let trial=meta.at("trial_registration",default:"")
      let url=meta.at("trial_registration_url",default:"")
      if trial!="" or url!="" {block([*Clinical trial registration:* #trial#if url!="" {[ #link(url)]}])}
    })
  }
  if not supp and "life-science-identifiers" in slots {slots.at("life-science-identifiers")}
  if not supp and meta.keywords_list.len()>0 {
    block(text(font:latin-sans,weight:"bold",size:8pt)[Keywords: #meta.keywords_list.join(", ")])
  }
  let body=slots.body
  let parts=if body.func() == [].func() {body.children} else {(body,)}
  let results=false
  for p in parts {
    if p.func()==heading and p.depth==1 { results=not supp and lower(p.body.at("text",default:"")) in ("results","results and discussion") }
    if results {
      show footnote: f=>context [ (#f.body)#metadata(f.location()) <frontiers-inline-note>]
      p
    } else {p}
  }
  for (lbl,k,ok) in (
    ([Conflict of Interest Statement],"competing-interests",not supp),
    ([Author Contributions],"credit",named),
    ([Funding],"funding",named),
    ([Acknowledgments],"acknowledgements",named),
    ([Ethics Statement],"ethics",not supp),
    ([Supplemental Data],"supplementary-information",not supp),
    ([Data Availability Statement],"data-availability",not supp),
    ([Generative AI Statement],if meta.is_blind {"ai-declaration-blind"} else {"ai-declaration"},not supp),
  ) {if ok and k in slots {heading(numbering:none,lbl); slots.at(k)}}
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:5.4pt,entry-spacing:5pt)
  }
  if "tables" in slots {slots.at("tables")}
  context {
    let figures=query(figure.where(kind:image)).map(f=>(figure:f,parts:oni-parts(f))).filter(x=>x.parts!=none and (x.parts.title!=none or x.parts.translated!=none or x.parts.note!=none))
    if figures.len()>0 or "figure-captions" in slots {
      heading(numbering:none)[Figure captions]
      for item in figures {
        let f=item.figure; let p=item.parts
        set text(size:12pt)
        set par(first-line-indent:0pt,justify:false)
        if p.title!=none {
          block(width:100%,[
            #if f.numbering!=none {strong([#f.supplement #numbering(f.numbering,..f.counter.at(f.location())). ])}
            #p.title
          ])
        }
        if p.translated!=none {block(above:.35em,p.translated)}
        if p.note!=none {block(above:.35em,text(size:.85em,p.note))}
      }
      if "figure-captions" in slots {slots.at("figure-captions")}
    }
  }
  if "appendix" in slots {
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    slots.appendix
  }
}
