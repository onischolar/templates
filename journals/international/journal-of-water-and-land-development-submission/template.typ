#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let local=meta.lang_code=="en"
  let T(en,l)=if local{l}else{en}
  let F=[Fig.]
  let TB=T("Table","Table")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:0pt,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set align(center)
  show heading.where(level:1):h=>context{
    let title=if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}else{h.body}
    block(width:100%,sticky:true,above:13.8pt,below:8.7pt,align(center,text(size:12pt,weight:"bold",upper(title))))
  }
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:13.8pt,below:8.7pt)
  show heading.where(level:2):h=>context{
    let title=if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}else{h.body}
    block(width:100%,sticky:true,above:13.8pt,below:8.7pt,align(center,text(size:10pt,weight:"bold",upper(title))))
  }
  show heading.where(level:3):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"normal",weight:"bold")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:8.7pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  show figure.caption: it => context {
    if it.kind in (image, table) and it.numbering != none {
      block(width: 100%, sticky: it.kind == table, align(left, [#strong[#it.supplement #it.counter.display(it.numbering).] #it.body]))
    } else { it }
  }
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Appendix")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,n)
    render-bib(slots.bibliography,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:21pt)
  }
  let authors()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    for a in au{
      text(weight:"bold",a.name);parbreak()
      if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
      if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
      if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
    }
    s("author-note")
  }
  let abstract(n,b,kw)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",T("Keywords","Keywords")): #kw]}
  }
  let part=g("export_part")
  let titleblock()={
    block(width:100%,strong(meta.title))
    if not meta.is_blind{
      authors()
      if has(g("postal_address")){parbreak();g("postal_address")}
    }
  }
  if part=="title"{titleblock()}
  else if part=="cover"{titleblock();if not meta.is_blind{s("cover-letter")}}
  else{
    if part=="complete"{titleblock();pagebreak(weak:true)}
    block(width:100%,strong(meta.title))
    if part=="main" and not meta.is_blind{
      authors()
      if has(g("postal_address")){parbreak();g("postal_address")}
    }
    if has(s("abstract")){block(width:100%,[*Abstract:* #s("abstract")])}
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
    field([Introduction],s("introduction"))
    s("body")
    field([Conclusions],s("conclusion"))
    field([Abbreviations],s("abbreviations"))
    field([Supplementary material],s("supplementary-material"))
    if not meta.is_blind{
      field([Acknowledgements],s("acknowledgements"))
      field([Funding],s("funding"))
      field([Data availability],s("data-availability"))
    }
    heading(level:1,numbering:none,[Conflict of interests])
    if has(s("competing-interests")){s("competing-interests")}else{[Not applicable.]}
    heading(level:1,numbering:none,[Institutional review board statement])
    if has(s("ethics-statement")){s("ethics-statement")}else{[Not applicable.]}
    field([AI usage declaration],s("ai-declaration"))
    s("figures");s("tables");if has(s("figure-legends")){parbreak();s("figure-legends")}
    bib-section([References])
    appendix()
  }
}
