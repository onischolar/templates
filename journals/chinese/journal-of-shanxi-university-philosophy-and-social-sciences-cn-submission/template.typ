#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(a=>a.name).filter(has).dedup()
  let notes=if meta.is_blind{()}else{(("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")).filter(x=>has(field(x.first())))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let end-label(n)=label("sxu-note-"+str(n))
  set footnote(numbering:"①")
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:e=>none
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(end-label(n),numbering("①",n)))
  }
  let line-item(c,size:12pt,face:zh-serif,weight:"regular",where:left,after:6pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:where==left)
    align(where,c)
  })
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    if en and has(a.at("name_en",default:"")){a.name_en}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup()
    if units.len()>1 and ids.len()>0{super(ids.map(u=>str(units.position(x=>x==u)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"，"})
  let organizations(en:false)={
    let out=()
    for (i,u) in units.enumerate(){
      let translated=affiliations.find(a=>a.name==u and has(a.at("name_en",default:"")))
      let s=if en{if translated!=none{translated.name_en}}else{u}
      if has(s){out.push(if units.len()>1{[#(i+1). #s]}else{s})}
    }
    out.join(if en{"; "}else{"；"})
  }
  let first-note()=block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    line(length:35%,stroke:.5pt)
    for (k,l) in notes{[#strong[#l]#field(k)];parbreak()}
  })
  context{
    if notes.len()>0 and measure(first-note(),width:159.2mm).height < 45mm{
      place(bottom,float:true,clearance:7pt,first-note())
    }
  }
  line-item(meta.title,size:20pt,face:zh-strong,weight:"bold",where:center,after:10pt,sticky:true)
  if has(field("subtitle")){line-item([——#field("subtitle")],size:15pt,where:center,sticky:true)}
  if authors.len()>0{
    line-item(names(),size:12pt,where:center,sticky:true)
    if units.len()>0{line-item(organizations(),size:10.5pt,where:center,sticky:has(part("abstract")))}
  }
  if has(part("abstract")){line-item([#strong[提要：]#part("abstract")],size:10.5pt,sticky:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0{line-item([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  if has(field("clc")) or has(field("document_code")){
    line-item({
      if has(field("clc")){[中图分类号：#field("clc")]}
      if has(field("document_code")){h(2em);[文献标志码：#field("document_code")]}
    },size:10.5pt)
  }
  if has(field("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(field("title_en")){line-item(field("title_en"),size:14pt,face:latin-serif,weight:"bold",where:center,sticky:true)}
    if authors.len()>0{
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {line-item(names(en:true),size:11pt,face:latin-serif,where:center,sticky:true)}
      let a=organizations(en:true)
      if has(a){line-item(a,size:10.5pt,face:latin-serif,where:center,sticky:has(part("abstract-en")))}
    }
    if has(part("abstract-en")){line-item([#strong[Abstract: ]#part("abstract-en")],size:10.5pt,face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{line-item([#strong[Key words: ]#meta.keywords_en_list.join("; ")],size:10.5pt,face:latin-serif)}
  }
  context{
    if notes.len()>0 and measure(first-note(),width:159.2mm).height >= 45mm{first-note()}
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1",n.last())}
    else{[（#numbering("1",n.last())）]}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(font:zh-serif,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:set align(left)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  // Notes are printed once in a numbered list before references, including notes in figures.
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:9pt,p.note)))}
  })
  set math.equation(numbering:"(1)",number-align:end)
  context{
  if has(part("body")){part("body")}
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
  if has(part("appendix")){ render-appendix(part("appendix")) }
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  context{
    let entries=query(footnote)
    if entries.len()>0{
      line-item([注释：],face:zh-strong,weight:"bold",sticky:true)
      for f in entries{
        let n=counter(footnote).at(f.location()).first()
        line-item([#numbering("①",n)#end-label(n) #f.body],size:10.5pt,after:3pt)
      }
    }
  }
  if has(part("bibliography")){
    heading(numbering:none)[参考文献]
    render-bib(part("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
  }
}
