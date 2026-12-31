#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let value(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let part(k)=slots.at(k,default:none)
  let filled(k)=has(part(k))
  let blind=meta.is_blind
  let complete=value("export_file",d:"paper")=="complete"
  let authors=if blind{()}else{meta.authors}
  let year=value("conference_year")
  let editors=value("proceedings_editors")
  let surnames=authors.map(a=>a.at("family",default:a.name.split(" ").last()))
  let surname-line=if value("running_authors")!="" {value("running_authors")}else{surnames.join(", ",last:", and ")}
  let short-head=context {
    if not blind and surnames.len()>0 {
      let long=measure(text(surname-line,size:11pt,style:"italic")).width>468pt
      align(center,text(style:"italic",if long{[#surnames.first() et al.]}else{surname-line}))
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:("Times New Roman",)+latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:18pt,leading:1.5pt,spacing:1.5pt,justify:true)
  set page(paper:"us-letter",margin:1in,numbering:none,header-ascent:14pt,
    header:context {
      if counter(page).get().first()>1 {short-head}
    })
  set heading(numbering:"1.1",supplement:[Section])
  show heading: set text(weight:"bold",size:11pt)
  show heading: set par(first-line-indent:0pt,justify:false,leading:1.5pt)
  show heading: set block(above:12.5pt,below:6pt,sticky:true)
  show heading.where(level:1): hd=>block(width:100%,sticky:true,{
    if hd.numbering!=none {counter(heading).display(hd.numbering);h(18pt)}
    upper(hd.body)
  })
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[: ])
  show figure.caption: set text(size:11pt)
  show figure.caption: it=>block(width:100%,sticky:it.position==top,{
    set par(first-line-indent:0pt,justify:true,leading:1.5pt)
    if measure(it.body).width<=468pt{align(center,it)}else{it}
  })
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt)
  set table(inset:3pt,align:left+top)
  set math.equation(numbering:"(1)")
  // WSC §2.8.2 expressly incorporates footnote material into the running text.
  // Preserve the note instead of stripping it.
  show footnote: n=>[ (#n.body)]
  show footnote.entry: none
  set footnote.entry(separator:none)
  show link: set text(fill:blue)
  show raw.where(block:true):oni-raw-block
  let heading-plain(t)=heading(numbering:none,t)
  let declaration(k,t)=if filled(k){heading-plain(t);part(k)}
  let first-head=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
    text(style:"italic",[Proceedings of the #if year!=""{[#year ]}Winter Simulation Conference])
    if editors!="" {linebreak();text(style:"italic",editors)}
  })
  place(top+left,dy:-26pt,first-head)
  v(36pt)
  block(width:100%,below:25pt,sticky:true,align(center,text(weight:"bold",upper(meta.title))))
  if authors.len()>0 {
    let units=()
    let indices=()
    for a in authors {
      let uu=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="")
      let address=if a.at("address",default:"")!=""{a.address}else{a.at("location",default:"")}
      if uu.len()>0 and address!="" {uu=uu.map(x=>x+", "+address)}
      let ns=()
      for u in uu {
        if not units.contains(u){units.push(u)}
        ns.push(units.position(x=>x==u)+1)
      }
      indices.push(ns)
    }
    let shown=authors.enumerate().map(((i,a))=>{
      a.name
      if indices.at(i).len()>0{super(indices.at(i).map(str).join(","))}
    })
    align(center,shown.join(", ",last:", and "))
    if units.len()>0{
      v(12.5pt)
      for (i,u) in units.enumerate(){align(center,[#super(str(i+1))#u]);parbreak()}
    }
    v(18pt)
  }
  if filled("abstract"){heading-plain([ABSTRACT]);part("abstract")}
  if meta.keywords_list.len()>0{
    if complete {block(width:100%,above:6pt,text(style:"italic",[Keywords (checking copy): #meta.keywords_list.join(", ")]))}
    else{block(width:100%,above:6pt,text(style:"italic",if meta.lang_code=="zh"{[WSC 论文不列关键词。可选择「完整核对稿」查看。]}else{[WSC proceedings do not include keywords. Choose Complete checking copy to inspect them.]}))}
  }
  part("body")
  for k in ("figures","tables"){if filled(k){part(k)}}
  if not blind{
    if filled("acknowledgements") or filled("funding"){heading-plain([ACKNOWLEDGMENTS]);if filled("acknowledgements"){part("acknowledgements")};if filled("funding"){part("funding")}}
  }
  declaration("ai-use",[AI DISCLOSURE])
  if filled("appendix") {
    counter(heading).update(0)
    let data=part("appendix")
    let nodes=data.at("children",default:(data,))
    let first=nodes.any(x=>x.func()==heading and x.depth==1)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): it=>context block(width:100%,above:12.5pt,below:6pt,sticky:true,strong({
      numbering("A",counter(heading).at(it.location()).first())
      h(18pt)
      upper(it.body)
    }))
    if not first{heading(level:1)[Appendix]}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    let appno(n)=[#numbering("A",calc.max(1,counter(heading).get().first())).#n]
    set figure(numbering:appno)
    set math.equation(numbering:n=>[(#appno(n))])
    data
  }
  if filled("bibliography") or filled("bib_manual"){
    heading-plain([REFERENCES])
    if filled("bibliography"){render-bib(part("bibliography"),size:9pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:18pt)}
    else{set text(size:9pt);part("bib_manual")}
  }
  declaration("additional-reading",[ADDITIONAL READING])
  if not blind and (filled("biography") or authors.any(a=>has(a.at("email",default:"")))){
    heading-plain([AUTHOR BIOGRAPHIES])
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if filled("biography"){part("biography")}
    for a in authors{if has(a.at("email",default:"")){block([#strong(upper(a.name)): #a.email])}}
  }
}
