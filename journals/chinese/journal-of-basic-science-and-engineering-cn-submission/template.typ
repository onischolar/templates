#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let cap=block(width:100%,sticky:p.above,{
      set text(font:if p.kind==table{zh-strong}else{zh-serif},size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,justify:false)
      show block.where(above:0.35em):set text(font:latin-serif,size:8pt,top-edge:8pt)
      align(center,p.captions)
    })
    if p.above{p.words;cap;p.body}else{p.body;cap}
    if p.note!=none{block(width:100%,above:2pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let indices(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if units.len()>1 and indices(a,en:en).len()>0{super(indices(a,en:en).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:56.7pt,top:70pt,bottom:60pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,sz:10.5pt,face:zh-serif,where:left,gap:3pt,pitch:15.75pt,inset:0pt,weight:"regular",sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,inset:(x:inset),sticky:sticky,{
      set text(font:face,size:sz,top-edge:sz,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - sz),spacing:calc.max(1pt,pitch - sz),justify:where==left)
      align(where,c)
    })
  }
  let notes=()
  if not meta.is_blind{
    for (k,l) in (("received","收稿日期"),("funding","基金项目"),("author_profile","作者简介"),("corresponding","通信作者")){
      if has(get(k)){notes.push([#strong[#l：]#get(k)])}
    }
    for a in authors{
      if has(a.at("email",default:"")){notes.push([#a.name　E-mail: #a.email])}
    }
  }
  let note-body=if notes.len()>0{
    line(length:28%,stroke:.5pt)
    for n in notes{row(n,sz:7.5pt,pitch:11.5pt,gap:1pt)}
  }
  if notes.len()>0{
    context{
      if measure(note-body,width:481.88pt).height < 160pt{
        place(bottom,float:true,clearance:5.25pt,note-body)
      }else{note-body}
    }
  }
  if has(get("classification")){row([中图分类号：#get("classification")],gap:1.5pt)}
  row(meta.title,sz:22pt,face:zh-strong,weight:"bold",where:center,gap:7pt,pitch:32pt)
  if has(get("subtitle")){row(get("subtitle"),sz:16pt,face:zh-strong,where:center,gap:4pt,pitch:23pt)}
  if has(names()){row(names(),sz:14pt,face:zh-fangsong,where:center,gap:5pt,pitch:19pt)}
  if has(address()){row([（#address()）],sz:7.5pt,where:center,gap:3pt,pitch:11.5pt)}
  if has(slot("abstract")){row([#strong[摘要：]#slot("abstract")],inset:21pt)}
  if meta.keywords_list.len()>0{row([关键词：#meta.keywords_list.join("；")],face:zh-strong,sz:9pt,inset:21pt,pitch:13.5pt)}
  set footnote.entry(separator:line(length:28%,stroke:.5pt),clearance:5pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len() <= 3{numbering("1.1",..n)}
    else if n.len()==4{numbering("(1)",n.last())}
    else{numbering("①",n.last())}
  })
  show heading.where(level:1):set text(font:zh-serif,size:14pt,top-edge:14pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,top-edge:10.5pt)
  show heading.where(level:3):set text(font:zh-strong,size:10.5pt,top-edge:10.5pt)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:5.25pt)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:5.25pt)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:5.25pt)
  show heading.where(level:1):set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:2):set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:3):set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.body in ([前言],[引言],[序言]){
      counter(heading).update(0)
      text(size:10.5pt,font:zh-serif,h.body)
    }else{h}
  }
  show heading.where(level:4):h=>[#text(font:zh-serif,size:10.5pt,weight:"regular")[#if h.numbering!=none{numbering(h.numbering,..counter(heading).get())} #h.body] ]
  show heading.where(level:5):set text(font:zh-serif,size:10.5pt)
  set figure(numbering:"1",gap:3pt)
  set figure.caption(separator:h(.8em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  oni-run-in-headings(slot("body"),levels:(4,))
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],gap:3pt)}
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
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:5.25pt,below:5.25pt,sticky:true,text(font:zh-strong,size:10.5pt)[参考文献 (References)])
    render-bib(slot("bibliography"),size:7.5pt,leading:4pt,hanging-indent:1.5em)
  }
  if has(get("title_en")){row(get("title_en"),sz:14pt,face:latin-serif,where:center,gap:8pt,pitch:19pt,weight:"bold",sticky:true)}
  if has(names(en:true)){row(names(en:true),face:latin-serif,where:center,pitch:15.75pt,sticky:has(address(en:true)) or has(slot("abstract-en")))}
  if has(address(en:true)){row([(#address(en:true))],sz:7.5pt,face:latin-serif,where:center,pitch:11.5pt,sticky:has(slot("abstract-en")))}
  if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],face:latin-serif,gap:4pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
}
