#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    let cap=block(width:100%,sticky:p.above,below:if p.above{5pt}else{0pt},above:if p.above{0pt}else{4pt},{
      set text(font:zh-serif,size:9pt,top-edge:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
      set align(center)
      show figure.caption:set align(center)
      p.captions
    })
    if p.above{p.words;cap;align(center,p.body)}
    else{align(center,p.body);cap}
    if p.note!=none{block(width:100%,above:2pt,align(left,text(size:8.5pt,p.note)))}
    p.footnotes
  })
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let en-unit(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or en-unit(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let is-contact(a)=a.at("corresponding",default:false)
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if units.len()>1 and ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let address(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}
    #if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,fs:9pt,face:zh-serif,where:left,gap:2.5pt,pitch:14.5pt,inset:0pt,weight:"regular")=if has(c){
    block(width:100%,above:gap,below:gap,inset:(x:inset),{
      set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
      set par(first-line-indent:0pt,leading:calc.max(1pt,pitch - fs),spacing:calc.max(1pt,pitch - fs),justify:where==left)
      align(where,c)
    })
  }
  let notes=()
  if not meta.is_blind{
    if has(get("received")){notes.push([收稿日期：#get("received")])}
    if has(get("funding")){notes.push([基金项目：#get("funding")])}
    if has(get("author_bio")){notes.push([作者简介：#get("author_bio")])}
    let mails=authors.filter(is-contact).map(a=>a.at("email",default:"")).filter(has).dedup()
    let contact=(get("correspondence"),get("contact"),mails.join("; ")).filter(has).join("，")
    if has(contact){notes.push([通信作者：#contact])}
  }
  let front={
    row([#meta.title#if notes.len()>0{footnote(numbering:_=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      for n in notes{n;parbreak()}
    })}],fs:18pt,face:zh-strong,where:center,weight:"bold",gap:8pt,pitch:24pt)
    if notes.len()>0{counter(footnote).update(0)}
    if has(names()){row(names(),fs:12pt,face:zh-serif,where:center,pitch:15pt)}
    if has(address()){row([（#address()）],fs:10.5pt,face:zh-serif,where:center,pitch:15pt)}
    if has(slot("abstract")){row([#strong[摘　要：]#slot("abstract")],fs:10.5pt,pitch:15.75pt)}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,pitch:15.75pt)}
    if has(get("clc")) or has(get("article_number")) or has(get("doi")){
      row([#if has(get("clc")){[#strong[中图分类号：]#get("clc")]}#if has(get("article_number")){h(2em);[#strong[文章编号：]#get("article_number")]}#if has(get("doi")){h(2em);[#strong[DOI：]#get("doi")]}],fs:10.5pt)
    }
    if has(get("title_en")){row(get("title_en"),fs:14pt,face:latin-serif,where:center,gap:5pt,pitch:21pt,weight:"bold")}
    if has(names(en:true)){row(names(en:true),fs:10.5pt,face:latin-serif,where:center,pitch:14pt)}
    if has(address(en:true)){row([(#address(en:true))],fs:9pt,face:latin-serif,where:center,pitch:11pt)}
    if has(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],fs:10.5pt,face:latin-serif,pitch:15.75pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,face:latin-serif,pitch:15.75pt)}
  }
  front
  set footnote.entry(separator:line(length:30%,stroke:.5pt),clearance:5pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:"1.1",supplement:[节])
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show heading.where(level:1):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading.where(level:2):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:zh-sans,size:10.5pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)

  if has(slot("body")){slot("body")}
  if not meta.is_blind and has(slot("acknowledgements")){row([（致谢：#slot("acknowledgements")）],fs:10.5pt,pitch:15pt)}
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
    block(width:100%,above:6pt,below:4pt,sticky:true,text(font:zh-strong,size:10.5pt)[参考文献：])
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,hanging-indent:1.5em)
  }

}
