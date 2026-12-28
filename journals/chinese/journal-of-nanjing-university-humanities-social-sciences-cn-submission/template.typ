#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw-units.dedup(key:u=>u.name)
  let numbers(a)=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let unit-en(u)=raw-units.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>[
    #if en and has(a.at("name_en",default:"")){a.name_en}else{a.name}
    #if units.len()>1 and numbers(a).len()>0{super(numbers(a).join(","))}
  ]).join(if en{[, ]}else{[　]})
  let affiliations(en:false)=units.enumerate().filter(((i,u))=>not en or unit-en(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{unit-en(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:88pt,top:78pt,bottom:78pt),numbering:"1")
  set text(font:zh-serif,size:10.29pt,top-edge:10.29pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6.51pt,spacing:6.51pt)
  let row(c,fs:8.83pt,face:zh-fangsong,where:left,gap:4pt,weight:"regular",inset:0pt,pitch:15.72pt)=block(width:100%,above:gap,below:gap,inset:(x:inset),{
    set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
    set par(first-line-indent:0pt,justify:where==left,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs))
    align(where,c)
  })
  row(meta.title,fs:19.7pt,face:zh-strong,where:center,gap:10pt,pitch:24pt)
  if authors.len()>0{row(names(),fs:13.68pt,face:zh-kai,where:center,gap:5pt,pitch:18pt)}
  if units.len()>0{row([（#affiliations()）],where:center,gap:3pt)}
  if has(slot("abstract")){row([#text(font:zh-strong)[摘　要：]#slot("abstract")],inset:21pt,gap:8pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],inset:21pt)}
  if authors.len()>0 and has(get("funding")){row([#text(font:zh-strong)[基金项目：]#get("funding")],inset:21pt)}
  let number-head(..args)={
    let a=args.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[(#numbering("一",n))]}
    else if a.len()==3{[#n.]}
    else{[(#n)]}
  }
  set heading(numbering:number-head)
  show heading:set text(font:zh-kai,size:11pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-fangsong,size:13.68pt,top-edge:13.68pt)
  show heading:set par(first-line-indent:0pt,leading:3.12pt,justify:false)
  show heading:set block(above:9pt,below:9pt,sticky:true)
  show heading.where(level:1):h=>align(center,h)
  set footnote.entry(separator:line(length:30%,stroke:.5pt),clearance:7pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:7.76pt,top-edge:7.76pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.17pt,spacing:4.17pt,justify:true)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:8.83pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6.51pt,below:6.51pt)
  set table(align:left+top)
  show table.cell:set text(size:8.83pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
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
  if has(slot("appendix")){ render-appendix(slot("appendix")) }
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")])}
  // The note CSL also computes bibliography entries. Do not print them again:
  // they have already been printed in their footnotes. The alternate style
  // is selected in the manuscript citation settings; the layout can also be set.
  let chosen=lower(str(get("style")))
  let author-date= get("reference_layout")=="author-date" or chosen.contains("著者—出版年") or chosen.contains("%e8%91%97%e8%80%85%e2%80%94%e5%87%ba%e7%89%88%e5%b9%b4")
  if author-date and (has(slot("bibliography")) or has(slot("bib_manual"))){
    block(width:100%,above:10pt,below:6pt,sticky:true,text(font:zh-strong,size:10.29pt)[参考文献])
    set text(size:8.83pt,top-edge:8.83pt)
    set par(first-line-indent:0pt,leading:4.17pt,spacing:4.17pt,hanging-indent:2em,justify:false)
    if has(slot("bib_manual")){slot("bib_manual")}
    // The journal's author-date list is unnumbered. Keep the CSL ordering,
    // entry bodies and link targets; omit only the displayed number label.
    let entries=slots.at("bib_entries",default:()).map(e=>(..e,label:none))
    oni-bib-default(mode:"hanging",entries:entries,hanging-indent:2em,leading:4.17pt)
  }else if has(slot("bib_manual")){
    // Preserve material explicitly entered by the author; no generated list.
    row(slot("bib_manual"),fs:8.83pt,face:zh-serif)
  }
  if authors.len()>0{
    if has(get("author_bio")){row([作者简介：#get("author_bio")])}
    if has(get("contact")){row([联系方式：#get("contact")])}
    for a in authors{if has(a.at("email",default:"")){row([#a.name　E-mail: #a.email])}}
  }
  if has(get("title_en")){row(get("title_en"),fs:12pt,face:latin-serif,weight:"bold",where:center,gap:8pt,pitch:16pt)}
  if authors.any(a=>has(a.at("name_en",default:""))){row(names(en:true),face:latin-serif,where:center,fs:10pt)}
  if units.any(u=>unit-en(u)!=none){row([(#affiliations(en:true))],face:latin-serif,where:center)}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,fs:9.5pt,pitch:15pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:9.5pt,pitch:15pt)}
}
