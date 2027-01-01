#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{5pt}else{0pt},{
      set text(font:zh-serif,size:10.5pt,weight:"regular")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:8pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(if p.above{left}else{center},p.note)
    })}
    if p.above{p.words;caps;p.body;note}
    else{p.body;caps;note}
    p.footnotes
  })
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=str(names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if ns.len()>0{super(ns.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>0{[#{idx(x) + ")"} ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"},top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(16.5pt-size,4pt),spacing:calc.max(16.5pt-size,4pt),justify:a==left and not bold)
      align(a,c)
    })
  }
  let info=()
  if not meta.is_blind{
    let dates=(("Received",f("received")),("Accepted",f("accepted")),("Online (CNKI)",f("online_date"))).filter(x=>has(x.last()))
    if dates.len()>0{info.push(dates.map(x=>[#strong[#x.first(): ]#x.last()]).join("; "))}
    if has(f("funding_en")){info.push([#strong[Foundation: ]#f("funding_en")])}
    if has(f("correspondence_en")){info.push([#strong[Corresponding author: ]#f("correspondence_en")])}
  }
  let section=(f("section"),f("section_en")).filter(has).join(" / ")
  if has(section){row([【#section】],font:zh-strong,size:10.5pt,bold:true,a:left)}
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set footnote(numbering:"(1)")
  let first-note=if info.len()>0{footnote(numbering:_=>[],{for x in info{x;parbreak()}})}
  row([#meta.title#first-note],size:21pt,font:zh-serif,bold:true,a:center,sticky:true,space:10pt)
  if info.len()>0{counter(footnote).update(0)}
  if has(f("subtitle")){row([——#f("subtitle")],size:14pt,a:center,sticky:true)}
  row(authorline(),size:14pt,font:zh-serif,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{row(u.join("；"),size:9pt,a:center,sticky:true);v(7pt)}
  if has(s("abstract")){row([#text(font:zh-sans,weight:"bold")[摘　要：] #s("abstract")],size:10.5pt,font:zh-kai)}
  if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关 键 词：] #meta.keywords_list.join("；")],size:10.5pt,font:zh-serif)}
  if has(f("clc")) or has(f("document_code")) or has(f("doi")) {
    row([#if has(f("clc")){[#strong[中图分类号：]#f("clc")]}#if has(f("document_code")){h(2em);[#strong[文献标识码：]#f("document_code")]}#if has(f("doi")){h(2em);[#strong[DOI：]#f("doi")]}],size:9pt)
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{v(9pt)}

  row(f("title_en"),font:latin-serif,size:21pt,bold:true,a:center,sticky:true)
  if has(f("subtitle_en")){row([— #f("subtitle_en")],font:latin-serif,size:12pt,a:center,sticky:true)}
  row(authorline(en:true),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{
    row(eu.join("; "),font:latin-serif,a:center,sticky:true)
  }
  if has(s("abstract-en")){
    context {
      let short = measure(s("abstract-en"),width:150mm).height < 90pt
      row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10.3pt,sticky:short and meta.keywords_en_list.len() > 0)
    }
  }
  if meta.keywords_en_list.len()>0{row([#strong[Key Words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}

  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):it=>{
    if it.numbering!=none and it.body in ([引言],[前言],[结语]){
      block(width:100%,sticky:true,it.body)
      if it.body != [结语]{counter(heading).update(0)}
    }else{it}
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:latin-serif.slice(0,3)+zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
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
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")],size:10.5pt,font:zh-kai)}
  if not meta.is_blind{
    if has(f("funding")){row([#strong[基金项目：]#f("funding")],size:9pt)}
    if has(f("author_bio")){row([#strong[作者简介：]#f("author_bio")],size:9pt)}
    let contact=(f("correspondence"),f("contact"),mail.join("；")).filter(has).join("；")
    if has(contact){row([#strong[通信作者：]#contact],size:9pt)}
    if has(f("author_contribution")){row([#strong[作者贡献：]#f("author_contribution")],size:9pt)}
  }
  let has-native-line(c)=c.func()==linebreak or c.fields().at("children",default:()).any(has-native-line)
  if has(s("bibliography")) or has(s("bib_manual")) or slots.bib_entries.len()>0{
    v(8pt)
    row([参考文献 / References：],font:zh-sans,bold:true,size:10.5pt,sticky:true)
    let tr=(:)
    for ln in f("translated_refs").split("\n"){
      let v=ln.split("=")
      if v.len()>1 and v.first()!=""{tr.insert(v.first(),v.slice(1).join("="))}
    }
    if slots.bib_entries.len()>0 and tr.len()>0{
      render-bib(s("bib_manual"),size:8.8pt,leading:6pt,hanging-indent:2em)
      let entries=slots.bib_entries.map(e=>{
        let v=tr.at(e.key,default:none)
        if has(v) and e.lang!="en" and not has-native-line(e.body){e.insert("body",[#e.body#linebreak()#text(font:latin-serif,v)])}
        e
      })
      render-bib(oni-bib-default(mode:"hanging",entries:entries),size:8.8pt,leading:6pt,hanging-indent:2em)
    }else{render-bib(s("bibliography"),size:8.8pt,leading:6pt,hanging-indent:2em)}
  }
}
