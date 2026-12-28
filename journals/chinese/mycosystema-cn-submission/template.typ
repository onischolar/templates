#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict","anonymous_conflict"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show:oni-academic-defaults
  let en=meta.lang_code=="en"
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let bodyfont=if en{latin-serif}else{zh-serif}
  let authors=if meta.is_blind{()}else{meta.authors}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let num(u)=str(units.position(v=>v==u)+1)
  let english(u)=aff.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let names(translate:false)=authors.map(a=>{
    let n=a.at(if translate{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not translate or english(u)!=none)).dedup().map(num)
    let same=p("cofirst").replace("，",",").split(",")
    let mark=if a.name in same and a.at("corresponding",default:false){"#*"}else if a.name in same{"#"}else if a.at("corresponding",default:false){"*"}else{""}
    if has(n){[#n#if ids.len()>0 or mark!=""{super(ids.join(",")+mark)}]}
  }).filter(has).join(if translate or en{", "}else{"，"})
  let addresses(translate:false)=units.filter(u=>not translate or english(u)!=none).map(u=>[#num(u)#h(.5em)#if translate{english(u).name_en}else{u}])
  let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:if en{210mm}else{612pt},height:if en{297mm}else{810.8pt},margin:if en{(x:90pt,y:72pt)}else{(left:65.2pt,right:65.2pt,top:99.25pt,bottom:76.55pt)})
  set text(font:bodyfont,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  show:oni-figures.with(translated:if en{(:)}else{(image:[Fig.],table:[Table])},layout:parts=>{
    let caption=block(width:100%,sticky:parts.above,align(left,parts.captions))
    if parts.above{parts.words;caption;parts.body}else{parts.body;parts.words;caption}
    if parts.note!=none{block(width:100%,align(left,parts.note))}
    parts.footnotes
  })
  let row(c,size:11pt,font:bodyfont,bold:false,sticky:false,gap:4.5pt,justify:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,15.5pt-size),spacing:4.5pt,justify:justify)
      c
    })
  }
  row(meta.title,size:if en{18pt}else{22pt},font:if en{latin-serif}else{zh-sans},bold:en,sticky:true,gap:10pt)
  row(names(),size:if en{12pt}else{14pt},font:if en{latin-serif}else{zh-fangsong},bold:en,sticky:true)
  for unit in addresses(){row(unit,size:10pt,sticky:true,gap:2pt)}
  show footnote.entry:set text(font:bodyfont,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if not meta.is_blind and ((p("funding"),p("funding_en"),p("orcid"),p("correspondence"),p("received"),p("accepted")).any(has) or emails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("funding")){[#if en{[Funding: ]}else{[资助项目：]}#p("funding")];parbreak()}
      if has(p("funding_en")){[#p("funding_en")];parbreak()}
      if has(p("correspondence")) or emails.len()>0{[\*Corresponding author: #p("correspondence")#if emails.len()>0{h(.5em);emails.join("; ")}];parbreak()}
      if has(p("orcid")){[ORCID: #p("orcid")];parbreak()}
      if has(p("received")){[Received: #p("received")];parbreak()}
      if has(p("accepted")){[Accepted: #p("accepted")]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#text(font:if en{latin-serif}else{zh-strong},weight:"bold",if en{[Abstract: ]}else{[摘 要：]})#s("abstract")],font:if en{latin-serif}else{zh-kai},justify:true)}
  if meta.keywords_list.len()>0{row([#text(font:if en{latin-serif}else{zh-strong},weight:"bold",if en{[Keywords: ]}else{[关键词：]})#meta.keywords_list.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-kai})}
  if en{
    row(p("title_zh"),font:zh-sans,size:22pt,sticky:true,gap:10pt)
    if not meta.is_blind{row(p("authors_zh"),font:zh-fangsong,size:14pt,sticky:true);row(p("affiliations_zh"),font:zh-serif,size:10pt,sticky:true)}
    if has(p("abstract_zh")){row([#text(font:zh-strong,weight:"bold")[摘 要：]#p("abstract_zh")],font:zh-kai,justify:true)}
    if has(p("keywords_zh")){row([#text(font:zh-strong,weight:"bold")[关键词：]#p("keywords_zh")],font:zh-kai)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,justify:true)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }else{
    row(p("title_en"),size:18pt,font:latin-serif,bold:true,sticky:true,gap:10pt)
    row(names(translate:true),size:12pt,font:latin-serif,bold:true,sticky:true)
    for unit in addresses(translate:true){row(unit,size:10pt,font:latin-serif,sticky:true,gap:2pt)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,justify:true)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(font:if en{latin-serif}else{zh-fangsong},size:16pt,weight:"bold")
  show heading.where(level:2):set text(font:if en{latin-serif}else{zh-strong},size:if en{12pt}else{11pt},weight:"bold")
  show heading.where(level:3):set text(font:if en{latin-serif}else{zh-strong},size:11pt,weight:"bold")
  show heading:it=>{
    let intro=it.level==1 and it.body in ([引言],[前言],[Introduction],[INTRODUCTION])
    block(width:100%,sticky:true,[
      #if it.numbering!=none and not intro{counter(heading).display(it.numbering);h(.5em)}
      #if en and it.level==1{upper(it.body)}else{it.body}
    ])
    if intro{counter(heading).update(0)}
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:if en{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:4.5pt,below:4.5pt)
  show figure.caption:set text(font:if en{latin-serif}else{zh-strong},size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:2.5pt))
  show table.cell:set text(font:bodyfont,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:if en{[Eq.]}else{[式]})
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){
    heading(numbering:none)[#if en{[Acknowledgments]}else{[致谢]}]
    s("acknowledgements")
  }
  if not meta.is_blind and has(p("author_contribution")){
    heading(numbering:none)[#if en{[Author contributions]}else{[作者贡献]}]
    p("author_contribution")
  }
  if has(p("conflict")){
    heading(numbering:none)[#if en{[Conflict of interest]}else{[利益冲突声明]}]
    p("conflict")
  }
  if has(s("bib_manual")) or has(s("bibliography")){
    row([\[REFERENCES\]],size:12pt,font:latin-serif,bold:true,sticky:true)
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:4pt,hanging-indent:2em)}
  }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(s("appendix")){ render-appendix(s("appendix")) }
}
