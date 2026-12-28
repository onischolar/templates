#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v) = v != none and v != "" and v != [] and v != ()
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let date = if blind { "" } else { meta.at("publication_date",default:"") }
  let url = if blind { "" } else { meta.at("openreview_url",default:"") }
  let running = if blind { [Under review as submission to TMLR] }
    else if has(date) { [Published in Transactions on Machine Learning Research (#date)] } else { [] }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,header-ascent:33pt,footer-descent:30pt,
    header:block(width:100%,spacing:0pt,{
      set text(font:latin-serif,size:10pt)
      if has(running) { block(width:100%,below:3pt,align(left,running)) }
      line(length:100%,stroke:.4pt)
    }), footer:context align(center,text(font:latin-serif,size:10pt,counter(page).display("1"))))
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set par(justify:true,leading:1pt,spacing:6pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set text(font:latin-sans,size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(justify:false)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(above:10pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set block(above:8pt,below:3pt,sticky:true)
  show heading.where(level:4):it=>strong(it.body)+h(1em)
  show heading.where(level:5):it=>strong(it.body)+h(1em)
  show ref:it=>{
    let el=it.element
    if it.form=="normal" and el!=none and el.func()==heading and el.depth>=4{link(it.target,el.body)}else{it}
  }
  set math.equation(numbering:"(1)")
  set figure(gap:11pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set text(font:latin-serif,size:10pt)
  show figure.caption:set par(justify:false)
  show table:set par(spacing:0pt)
  set table(inset:(x:4pt,y:3pt))
  set footnote.entry(separator:line(length:2in,stroke:.4pt),gap:3pt,clearance:8pt)
  show footnote.entry:set text(size:8pt)
  show link:l=>{show regex("\\S{32,}"):p=>p.text.clusters().chunks(8).map(c=>c.join()).join(sym.zws);l}
  block(width:100%,above:3.6pt,below:21.6pt,{
    set par(justify:false,leading:3pt)
    v(8pt)
    text(font:latin-sans,size:17.28pt,weight:"bold",meta.title)
  })
  if blind {block(strong([Anonymous authors \ Paper under double-blind review]))}
  else {
    for a in authors {
      let email=a.at("email",default:"")
      let aff=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup().join("; ")
      block(width:100%,below:5.76pt,{
        if has(email){grid(columns:(1fr,42%),column-gutter:8pt,align:(left,right),
          strong(a.name),text(size:9pt,style:"italic",link("mailto:"+email,email)))}
        else{strong(a.name)}
        if has(aff){block(above:0pt,below:0pt,text(size:9pt,style:"italic",aff))}
      })
    }
    if has(date) and has(url){block(above:8pt,[#strong[Reviewed on OpenReview:] #text(size:9pt,style:"italic",font:mono-stack,link(url))])}
  }
  if "abstract" in slots {
    block(width:100%,inset:(x:.5in),above:22pt,below:5pt,breakable:true,{
      block(width:100%,sticky:true,below:12pt,align(center,text(font:latin-sans,size:12pt,weight:"bold",[Abstract])))
      slots.abstract
    })
  }
  oni-run-in-headings(slots.body,levels:(4,5))
  let back-heading(title)={
    show heading.where(level:1):set text(size:10pt)
    show heading.where(level:1):set block(above:8pt,below:3pt,sticky:true)
    heading(level:1,numbering:none,title)
  }
  let impact=meta.at("broader_impact",default:"")
  if has(impact){back-heading([Broader Impact Statement]);impact}
  let credit=meta.at("author_contributions",default:"")
  if not blind and has(credit){back-heading([Author Contributions]);credit}
  if not blind and "acknowledgements" in slots{
    back-heading([Acknowledgments]);slots.acknowledgements
  }
  if has(slots.at("bibliography",default:[])){
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:10pt,leading:1pt,entry-spacing:6pt)
  }
  if "appendix" in slots {
    let body=slots.appendix
    let entries=if body.has("children"){body.children}else{(body,)}
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    if not entries.any(x=>x.func()==heading and x.depth==1){heading(level:1)[Appendix]}
    oni-run-in-headings(body,levels:(4,5))
  }
}
